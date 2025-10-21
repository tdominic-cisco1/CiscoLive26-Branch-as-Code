pipeline {
    agent {
        docker {
            image 'danischm/nac:0.1.6'
            label 'digidev'
            args '-u root'
        }
    }

    options {
        disableConcurrentBuilds()
        newContainerPerStage()
        timeout(time: 1, unit: 'HOURS')
    }

    environment {
        Appliance = credentials('Appliance')
        AP = credentials('AP')
        AP2 = credentials('AP2')
        Switch1 = credentials('Switch1')
        Switch2 = credentials('Switch2')
        org_name = 'CX Meraki Lab'
        domain = 'EMEA'
        org = 'netascode'
        org_admin = 'netascode-admin'
        org_admin_email = 'admin-branch@netascode.cisco.com'
        v3_auth_pass = 'Cisco12345'
        v3_priv_pass = 'Cisco12345'
        local_status_page_username = 'admin'
        local_page_username = 'admin'
        local_status_page_password = 'Cisco!12345C60972A'
        local_page_password = 'Cisco!12345C60972A'
        radius_accounting_server1_secret = 'Cisco12345!'
        radius_server1_secret = 'Cisco12345!'
        snmp_username = 'admin'
        snmp_passphrase = 'Cisco12345'
        MERAKI_API_KEY_BRANCH = credentials('MERAKI_API_KEY_BRANCH')
        MERAKI_API_KEY = credentials('MERAKI_API_KEY_BRANCH')
        WEBEX_TOKEN = credentials('WEBEX_TOKEN')
        WEBEX_ROOM_ID = 'Y2lzY29zcGFyazovL3VzL1JPT00vNTFmMGNmODAtYjI0My0xMWU5LTljZjUtNWY0NGQ2ZTlmYWY0'
        GIT_COMMIT_MESSAGE = sh(script: 'git config --global --add safe.directory "*" && git log -1 --pretty=%B ${GIT_COMMIT}', returnStdout: true).trim()
        GIT_COMMIT_AUTHOR = sh(script: 'git show -s --pretty=%an', returnStdout: true).trim()
        GIT_EVENT = "${env.CHANGE_ID != null ? 'Pull Request' : 'Push'}"
        TF_VAR_meraki_api_key = "${MERAKI_API_KEY_BRANCH}"
    }

    stages {
        stage('Prepare') {
            steps {
                script {
                    echo "📦 Starting merge model process in ./workspaces..."

                    dir('workspaces') {
                        sh "find . ! -name 'main.tf' ! -name '.' -print"

                        echo "🚀 Running terraform init..."
                        sh """
                            terraform init || {
                                echo '❌ terraform init failed.'
                                exit 1
                            }
                        """

                        echo "⚙️ Running terraform apply..."
                        sh """
                            terraform apply -auto-approve || {
                                echo '❌ terraform apply failed.'
                                exit 1
                            }
                        """

                        echo "📄 Checking for merged_configuration.nac.yaml..."
                        sh """
                            if [ ! -f merged_configuration.nac.yaml ]; then
                                echo "❌ merged_configuration.nac.yaml not found!"
                                exit 1
                            else
                                echo "✅ merged_configuration.nac.yaml created successfully."
                            fi
                        """

                        sleep 5
                        sh 'ls -lh merged_configuration.nac.yaml'
                        sh "chmod 644 merged_configuration.nac.yaml"
                        stash includes: 'merged_configuration.nac.yaml', name: 'mergedConfig'
                    }
                }
            }
            post {
                always {
                    archiveArtifacts artifacts: 'workspaces/merged_configuration.nac.yaml', allowEmptyArchive: true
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
            steps {
                script {
                    sh "rm -rf .terraform/modules"
                    sh "terraform get -update"
                    sh "terraform init -input=false"
                    sh "terraform plan -out=plan.tfplan -input=false"
                    sh "terraform show -no-color plan.tfplan > plan.txt"
                    sh "terraform show -json plan.tfplan | jq > plan.json"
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
            steps {
                script {
                    sh "terraform init -input=false"
                    sh "terraform apply -input=false -auto-approve plan.tfplan"
                    
                    // Archive the terraform state for potential cleanup
                    archiveArtifacts artifacts: 'terraform.tfstate, .terraform.lock.hcl', allowEmptyArchive: true
                    
                    // Store terraform state as a stash for cleanup
                    stash includes: 'terraform.tfstate, .terraform.lock.hcl, .terraform/**/*', name: 'terraformState'
                }
            }
        }

        stage('Test') {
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
            echo '⏳ Waiting 3 minutes before cleanup to allow review of successful deployment...'
            sleep 180
            echo '🧹 Running terraform destroy to clean up resources...'
            script {
                try {
                    // Restore terraform state from stash to handle ephemeral containers
                    unstash 'terraformState'
                    
                    echo "Current working directory: ${pwd()}"
                    sh "ls -la terraform.tfstate || echo 'No terraform.tfstate found'"
                    sh "ls -la .terraform/ || echo 'No .terraform directory found'"
                    
                    // Set the same environment variable used during apply
                    withEnv(["TF_VAR_meraki_api_key=${MERAKI_API_KEY_BRANCH}"]) {
                        sh "terraform init -input=false"
                        sh "terraform destroy -auto-approve"
                    }
                } catch (Exception e) {
                    echo "⚠️ Terraform destroy failed: ${e.getMessage()}"
                    echo "This may be due to ephemeral containers. State archived for manual cleanup if needed."
                }
            }
            cleanWs()
        }
        unsuccessful {
            script {
                echo "❌ Pipeline did not succeed. Sending notification and cleaning up..."
                try {
                    // Restore terraform state from stash to handle ephemeral containers
                    unstash 'terraformState'
                    
                    echo "Current working directory: ${pwd()}"
                    sh "ls -la terraform.tfstate || echo 'No terraform.tfstate found'"
                    sh "ls -la .terraform/ || echo 'No .terraform directory found'"
                    
                    // Set the same environment variable used during apply
                    withEnv(["TF_VAR_meraki_api_key=${MERAKI_API_KEY_BRANCH}"]) {
                        sh "terraform init -input=false"
                        sh "terraform destroy -auto-approve"
                    }
                } catch (Exception e) {
                    echo "⚠️ Terraform destroy failed: ${e.getMessage()}"
                    echo "Pipeline failed and cleanup also failed. State archived for manual cleanup."
                }
                cleanWs()
            }
        }
    }
}
