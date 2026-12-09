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
        
        stage('Terraform validate'){
            steps{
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