pipeline {
    environment {
        REGISTRY = "192.168.0.139:8082" 
        SONARQUBE_URL = "http://192.168.0.139:9000"
        DOCKER_IMAGE = "${REGISTRY}/demo-java-app:${BUILD_NUMBER}"
    }

    agent {
        docker {
            image "jenkins-runner:v1"
            args ''  
            registryUrl "http://192.168.0.139:8082"
            registryCredentialsId 'nexus-hub-creds'
        }
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main', url: 'https://github.com/atomiksan/demo-java-app.git'
            }
        }

        stage('Build and Test') {
            steps {
                sh 'mvn clean package'
            }
        }

       
        stage('SonarQube Analysis') {
            steps {
                withCredentials([string(credentialsId: 'sonarqube', variable: 'SONAR_TOKEN')]) {
                    sh 'mvn sonar:sonar -Dsonar.login=$SONAR_TOKEN -Dsonar.host.url=${SONARQUBE_URL}'
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                script {
                    docker.build("${DOCKER_IMAGE}")
                }
            }
        }

        stage('Push to Nexus') {
            steps {
                script {
                    docker.withRegistry("http://${REGISTRY}", 'nexus-hub-creds') {
                        docker.image("${DOCKER_IMAGE}").push()
                        docker.image("${DOCKER_IMAGE}").push("latest")
                    }
                }
            }
        }
    }
}
