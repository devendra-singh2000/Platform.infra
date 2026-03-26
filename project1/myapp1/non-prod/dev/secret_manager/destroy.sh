read -r -p "Enter the environment (dev/live) you want to run: " env
set -e

rm -rf .terraform
if [ "${env}" == "dev" ] || [ "${env}" == "live" ]; then
	terraform init
	terraform workspace list
	terraform workspace select "${env}"
	terraform fmt --recursive
	terraform destroy
else
	echo "Please enter correct environment"
fi
