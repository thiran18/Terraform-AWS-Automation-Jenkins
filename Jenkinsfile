pipeline{
    agent any

    stages{

        stage('checkout form github'){
            steps{
                checkout scm
                echo 'Source code checked out from GitHub.'
            }
        }

        stage('Check Terraform Files and Format IT'){
            steps{
                echo 'View Terraform version'
                sh 'terraform --version'
                echo 'Format Terraform .tf files'
                sh 'terraform fmt'
            }
        }

        stage('Check Terraform validate'){
            steps{
                echo 'validate Terraform .tf files'
                sh 'terraform validate'
            }
        }

        stage('Run Terraform init'){
            steps{
                sh 'terraform init'
            }
        }

        stage('Terraform Plan'){
            steps{
                sh 'terraform plan'
            }
        }

        stage('Approval for Terraform apply'){
            steps{
                input(
                    message: 'Review the terraform plan in the build log.Do you approve deploying these AWS resources?',
                    ok: 'Approve deployment'
                )
            }
        }

        stage('Terraform Apply'){
            steps{
                sh 'terraform apply --auto-approve'
            }
        }

        stage('Approval for Terraform destroy'){
            steps{
                input(
                    message: 'Review the builded infrastructure in the build log and aws console.Do you approve for destroy these AWS resources?',
                    ok: 'Approve destroy process'
                )
            }
        }
        
        stage('Wait for 1 min for verification in AWS console'){
            steps{
                echo 'Wait for 1 min for verification'
                sleep 60
            }
        }
        stage('Terraform destroy'){
            steps{
                sh 'terraform destroy --auto-approve'
            }
        }
    }

    post{
        success {
            echo 'Terraform deployment completed successfully.'
            echo 'Terraform destroy completed successfully.'
        }
        failure {
            echo 'Pipeline failed. Review the build logs before retry.'
        }
    }
}
