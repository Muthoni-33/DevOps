#!/usr/bin/env groovy
pipeline{
    agent any
    tools{
        maven 'maven'
        git 'git'
    }
    environment{
        REGISTRY="wamenju/maitho"
    }
    parameters{
        booleanParam(name: 'Test', defaultValue: true, description:'Tick to test')
    }
    stages{
        stage('Test'){
            when {
                expression{params.Test}
            }
            steps{
                script{
                    sh 'mvn clean test'
                }
            }
        }
        stage('Build'){
            steps{
                script{
                    sh 'mvn clean package'
                }
            }
        }
        stage('Build Image'){
            steps{
                script{
                    echo 'building docker image for the first time using Jenkins Pipeline Job'
                    sh "docker --version"
                    sh "docker build -t ${REGISTRY}:${env.IMAGE_NAME} ."
                }
            }
        }
        stage('Push') {
            steps {
                script {
                    withCredentials([usernamePassword(
                        credentialId: 'docker-hub',
                        usernameVariable: 'USER',
                        passwordVariable: 'PASS'
                    )]) {
                        // login to Docker Hub
                        sh "echo $PASS | docker login -u $USER --password-stdin"

                        // push Docker image
                        sh "docker push ${REGISTRY}:${env.IMAGE_NAME}"
                    }
                }
            }
        }
    }
}