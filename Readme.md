## Network as Code - nac-branch


Configuration of a small branch based on the following topology


![Small Branch](images/small-branch.png)


How to use this repository

1. configure the MERAKI API KEY for your own envoroment

``` export MERAKI_API_KEY=ABC1234 ```

2. Install the Validate and Test Tool

``` pip install nac-validate nac-test ```

3. Modify the configs as needed. 


File structure:

data folder: contains the templates and config files
templates: the robot tests (will be added)

workspaces: the pre-apply workspace to generate the config that will be pushed 

How To Run the setup:

1. > ⚠️ **Important Note:**  
> This step is **only required when using templates**.  
> If you are working with **simple configuration YAML files**, **please skip this step**.


Once the configs are prepared navigate to `workspace` folder and run "terraform init" and then "terraform apply"

This will generate the yaml file called `merged_configuration.nac.yaml` in this folder. This file contains the resolved config (take variables / configs and templates and resolve them in one final config file = config that will be pushed to Meraki Dash).  

2. Run nac-validate on this (resolved) configuration file. 
You can point the script to resolved model.yaml file (when exactuting step 1) or to /data directory when working with straight configs. 

``` nac-verify merged_configuration.nac.yaml ``` 

3. In the root of the repo and execute "terraform plan" and "terraform apply"

This will push config to the Meraki dash. 

4. Run the tests with 

When working with config files: 
``` nac-test --data ./data --templates ./templates --output ./tests_results ```

When working with templates: 
``` nac-test --data ./workspace/validate/model.yaml --templates ./templates --output ./tests_results ```

The test results will be saved in test_results folder (you can save elsehere as needed). 

