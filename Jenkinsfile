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
    }
}