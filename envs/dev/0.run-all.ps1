## Execute this script to run all necessary setup for the dev environment
## Check the Azure login: az account show. Should be "eatsy.pe@outlook.com"
## Run this to position inside the folder: "cd \envs\dev"
## Execute this to run the ps: ".\1.run-all.ps1"

# Run the fetch-tokens script with dot-sourcing to keep variables in current session
. ..\..\..\scripts\fetch-tokens.ps1 -Environment dev -KeyVaultName "AKVT01EU2IASPDEV"

# Now run terraform in the same session

#terraform plan
terraform apply -auto-approve