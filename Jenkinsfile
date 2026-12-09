pipeline{
    agent any

    stages{

        stage('checkout form github'){
            steps{
                checkout scm
                echo 'Source code checked out from GitHub.'
            }
        }
        stage('check Terraform '){
            steps{
                echo 'View Terraform version'
                sh 'terraform --version'
            }
        }

        stage('Terraform format'){
            steps{
                echo 'Format Terraform .tf files'
                sh 'terraform fmt'
            }
        }
        stage('Terraform validate'){
            steps{
                echo 'Validate Terraform .tf files'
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

        stage('Terraform Apply'){
            steps{
                sh 'terraform apply --auto-approve'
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
        }
        failure {
            echo 'Pipeline failed. Review the build logs before retry.'
        }
    }
}