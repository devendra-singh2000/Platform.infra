read -r -p "Enter the environment (dev) you want to run: " env
set -e

rm -rf .terraform
if [ "${env}" == "dev" ]; then
	terraform init
	terraform workspace list
	terraform workspace select "${env}"
	terraform fmt --recursive
	terraform apply
else
	echo "Please enter correct environment"
fi