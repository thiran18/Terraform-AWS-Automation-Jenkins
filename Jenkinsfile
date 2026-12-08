
pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout(true)
    }

    environment {
        AWS_DEFAULT_REGION = 'ap-south-1'
        TF_IN_AUTOMATION   = 'true'
        TF_INPUT           = 'false'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
                echo 'GitHub source code downloaded.'
            }
        }

        stage('Terraform Format Check') {
            steps {
                sh 'terraform fmt -check -recursive'
            }
        }

        stage('Terraform Init') {
            steps {
                sh 'terraform init -input=false'
            }
        }

        stage('Terraform Validate') {
            steps {
                sh 'terraform validate'
            }
        }

        stage('Terraform Plan') {
            steps {
                sh 'terraform plan -input=false -out=tfplan'
            }
        }

        stage('Create Approval') {
            steps {
                input(
                    message: 'Approve creation of AWS infrastructure?',
                    ok: 'Create Infrastructure'
                )
            }
        }

        stage('Terraform Apply') {
            steps {
                sh 'terraform apply -input=false -auto-approve tfplan'
            }
        }

        stage('Test Infrastructure') {
            steps {
                echo 'AWS infrastructure has been created.'
                echo 'You can inspect and test the AWS resources now.'
                input(
                    message: 'Have you finished testing? Approve to destroy AWS infrastructure.',
                    ok: 'Continue to Destroy'
                )
            }
        }

        stage('Terraform Destroy Plan') {
            steps {
                sh 'terraform plan -destroy -input=false -out=destroy.tfplan'
            }
        }

        stage('Terraform Destroy') {
            steps {
                sh 'terraform apply -input=false -auto-approve destroy.tfplan'
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: Infrastructure created, tested and destroyed.'
        }

        failure {
            echo 'Pipeline failed. Check the Jenkins console output.'
        }

        aborted {
            echo 'Pipeline aborted. Check whether AWS resources remain.'
        }
    }
}
