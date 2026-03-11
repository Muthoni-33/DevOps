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
    stages{
        stage('Build'){
            steps{
                script{
                    sh 'mvn clean package'
                }
            }
        }
    }
}