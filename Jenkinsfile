#!/usr/bin/env groovy
pipeline{
    agent any
    tools{
        maven 'maven'
        git 'git'
    }
    environment{
        REGISTRY="my-registry"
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
                    sh 'docker build -t java-demo:1.0 .'
                }
            }
        }
    }
}