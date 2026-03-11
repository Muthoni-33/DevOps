pipeline{
	agent any
	tools{
		maven 'maven'
		git 'default'
	}
	environment{
		REGISTRY="wamenju/maitho"
	}
	parameters{
		booleanParam(name:'Test', defaultValue:true, description:'tick to skip the Test stage')
	}
	stages{
		stage('init'){
			steps{
				script{
					sh """
						mvn build-helper:parse-version versions:set \
						-DnewVersion=\\\${parsedVersion.majorVersion}.\\\${parsedVersion.minorVersion}.\\\${parsedVersion.nextIncrementalVersion} \
						versions:commit
					"""
					def matcher = readFile('pom.xml') =~ /<version>(.+)<\/version>/
					if (matcher){
                        def version = matcher[0][1]
                        env.IMAGE_NAME ="${version}-${env.BUILD_NUMBER}"
                    }else{
                        echo 'error from the pom.xml version'
                    }
				}
			}
		}
		stage('Test'){
			when{
				expression{
					params.Test
				}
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
					sh "docker build -t ${REGISTRY}:${env.IMAGE_NAME} ."
				}
			}
		}
		stage('Push'){
			steps{
				script{
					withCredentials([usernamePassword(credentialsId: 'docker-hub', usernameVariable:'USER', passwordVariable:'PASS')]){
						sh "echo $PASS |docker login -u $USER --password-stdin"
						sh "docker push ${REGISTRY}:${env.IMAGE_NAME}"
					}
				}
			}
		}
		stage('Git Commit'){
            steps{
                script{
                    withCredentials([usernamePassword(credentialsId: 'gitlab-cred', usernameVariable:'USER', passwordVariable:'PASS')]){
                        sh """
                        git config user.name "Jenkins"
                        git config user.email "jenkins@gmail.com"

                        git add .
                        git commit -m "version bump ${BUILD_NUMBER} [skip ci]" || echo "No changes to commit"
                        git remote set-url origin https://$USER:$PASS@gitlab.com/Wamenju/maven-app.git
                        git push origin HEAD:main
                        """
                    }
                }
            }
        }
	}
}