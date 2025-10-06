pipeline {
    agent {
        docker {
            image 'danischm/nac:0.1.5-beta0'
            args '-v /var/run/docker.sock:/var/run/docker.sock' // If you need Docker in Docker
            label 'digidev'
            args '-u root'
        }
    }

    environment {
        Appliance = credentials('APPLIANCE_SERIAL')
        AP = credentials('AP_SERIAL')
        AP2 = credentials('AP2_SERIAL')
        Switch1 = credentials('SWITCH1_SERIAL')
        Switch2 = credentials('SWITCH2_SERIAL')
        org_name = 'CX Meraki Lab'
        domain = 'EMEA'
        org = 'netascode'
        org_admin = 'netascode-admin'
        org_admin_email = 'admin-branch@netascode.cisco.com'
        network_name = 'Unified Branch 2'
        MERAKI_API_KEY_BRANCH = credentials('MERAKI_API_KEY_BRANCH')
        DD_GITHUB_TOKEN = credentials('DD_GITHUB_TOKEN')
        DD_INTERNAL_GITHUB_TOKEN = credentials('DD_INTERNAL_GITHUB_TOKEN')
        WEBEX_TOKEN = credentials('WEBEX_TOKEN')
        WEBEX_ROOM_ID = 'Y2lzY29zcGFyazovL3VzL1JPT00vNTFmMGNmODAtYjI0My0xMWU5LTljZjUtNWY0NGQ2ZTlmYWY0'
        GIT_COMMIT_MESSAGE = sh(script: 'git config --global --add safe.directory "*" && git log -1 --pretty=%B ${GIT_COMMIT}', returnStdout: true).trim()
        GIT_COMMIT_AUTHOR = sh(script: 'git show -s --pretty=%an', returnStdout: true).trim()
        GIT_EVENT = "${env.CHANGE_ID != null ? 'Pull Request' : 'Push'}"
    }

    stages {
        stage('Prepare') {
            steps {
                script {
                    echo "📦 Starting merge model process in ./workspaces..."
                    dir('workspaces') {
                        sh "find . ! -name 'main.tf' ! -name '.' -print"
                        echo "🚀 Running terraform init..."
                        sh "terraform init || { echo '❌ terraform init failed.'; exit 1; }"
                        echo "⚙️ Running terraform apply..."
                        sh "terraform apply -auto-approve || { echo '❌ terraform apply failed.'; exit 1; }"
                        echo "📄 Checking for merged_configuration.nac.yaml..."
                        sh """
                            if [ ! -f merged_configuration.nac.yaml ]; then
                                echo "❌ merged_configuration.nac.yaml not found!"
                                exit 1
                            else
                                echo "✅ merged_configuration.nac.yaml created successfully."
                            fi
                        """
                    }
                    stash includes: 'workspaces/merged_configuration.nac.yaml', name: 'mergedConfig'
                }
            }
        }

        stage('Validate') {
            steps {
                script {
                    unstash 'mergedConfig'
                    
                    echo "🔍 Checking Terraform formatting..."
                    sh "terraform fmt -check | tee fmt_output.txt"
                    sh """
                        if grep -qE '\\.tf' fmt_output.txt; then
                            echo "❌ One or more Terraform files are not formatted correctly. Run 'terraform fmt' to fix them."
                            exit 1
                        else
                            echo "✅ All Terraform files are properly formatted."
                        fi
                    """

                    echo "🔍 Running nac-validate..."
                    sh "nac-validate ./workspaces/merged_configuration.nac.yaml | tee validate_output.txt"
                    sh """
                        if grep -q "ERROR" validate_output.txt; then
                            echo "❌ nac-validate failed with errors."
                            exit 1
                        else
                            echo "✅ nac-validate passed."
                        fi
                    """
                }
            }
            post {
                always {
                    archiveArtifacts artifacts: 'fmt_output.txt, validate_output.txt', allowEmptyArchive: true
                }
            }
        }

        stage('Plan') {
            when { branch 'main' }
            steps {
                script {
                    sh "rm -rf .terraform/modules"
                    sh "terraform get -update"
                    sh "terraform init -input=false"
                    sh "terraform plan -out=plan.tfplan -input=false"
                    sh "terraform show -no-color plan.tfplan > plan.txt"
                    sh "terraform show -json plan.tfplan | jq > plan.json"
                    // Note: The gitlab-comment.py script is GitLab specific and may need to be adapted
                    // for Jenkins (e.g., to comment on a GitHub PR or update a Jenkins build description).
                    // sh "python3 .ci/gitlab-comment.py"
                    echo "Skipping GitLab comment script in Jenkins."
                }
            }
            post {
                always {
                    archiveArtifacts artifacts: 'plan.json, plan.txt, plan.tfplan', allowEmptyArchive: true
                }
            }
        }

        stage('Deploy') {
            when { branch 'main' }
            steps {
                script {
                    sh "terraform init -input=false"
                    sh "terraform apply -input=false -auto-approve plan.tfplan"
                }
            }
        }

        stage('Test') {
            when { branch 'main' }
            parallel {
                stage('Integration') {
                    steps {
                        script {
                            unstash 'mergedConfig'
                            echo "Delaying integration tests for 60 seconds..."
                            sh "sleep 60"
                            sh "set -o pipefail && nac-test -d workspaces/merged_configuration.nac.yaml -t ./tests/templates -o ./tests/results |& tee test_output.txt"
                        }
                    }
                    post {
                        always {
                            archiveArtifacts artifacts: 'tests/results/*.html, test_output.txt, resolved.yaml', allowEmptyArchive: true
                            junit 'tests/results/xunit.xml'
                        }
                    }
                }
                stage('Idempotency') {
                    steps {
                        script {
                            sh """
                                terraform init -input=false
                                exit_code=0
                                terraform plan -input=false -out=idempotency.tfplan -detailed-exitcode || exit_code=\$?
                                terraform show -no-color idempotency.tfplan > idempotency_plan.txt
                                
                                if [ "\$exit_code" -eq 2 ]; then
                                    echo "❌ Terraform plan detected changes! Idempotency test failed."
                                    echo "🗜️ Showing plan output:"
                                    cat idempotency_plan.txt
                                    exit 1
                                elif [ "\$exit_code" -eq 0 ]; then
                                    echo "✅ Terraform is idempotent. No changes detected."
                                else
                                    echo "⚠️ Terraform plan failed with an unexpected exit code: \$exit_code"
                                    exit \$exit_code
                                fi
                            """
                        }
                    }
                    post {
                        always {
                            archiveArtifacts artifacts: 'idempotency_plan.txt, idempotency.tfplan', allowEmptyArchive: true
                        }
                    }
                }
            }
        }
    }

    post {
        success {
            echo '✅ Pipeline succeeded. Sending notification...'
            // sh "python3 .ci/webex-notification-gitlab.py -s" // Adapt this script for Jenkins
        }
        failure {
            echo '❌ Pipeline failed. Sending notification...'
            // sh "python3 .ci/webex-notification-gitlab.py -f" // Adapt this script for Jenkins
        }
    }
}
