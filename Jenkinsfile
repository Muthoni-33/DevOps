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
        stage('Push'){
            steps{
                script{
                    withCredentials([usernamePassword(credentialsId: 'docker-hub', usernameVariable:'USER', passwordVariable:'PASS')]){
                        sh "echo $PASS | docker login : -u $USER --password-stdin"
                        sh "docker push ${REGISTRY}:${env.IMAGE_NAME} "
                    }
                }
            }
        }
    }
}