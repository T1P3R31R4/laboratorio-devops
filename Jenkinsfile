pipeline {
    agent any

    stages {

        stage('Checkout') {
            steps {
                echo 'Baixando codigo do GitHub'
                checkout scm
            }
        }

        stage('Build') {
            steps {
                echo 'Preparando a aplicacao'

                sh '''
                    python3 -m py_compile src/app.py
                '''
            }
        }

        stage('Test') {
            steps {
                echo 'Executando testes automatizados'

                sh '''
                    PYTHONPATH=. python3 -m unittest discover -s tests -v
                '''

                echo 'Testes concluidos com sucesso'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                echo 'Iniciando analise estatica'

                withSonarQubeEnv('SonarQube-Local') {
                    withCredentials([
                        string(
                            credentialsId: 'sonar-token',
                            variable: 'SONAR_TOKEN'
                        )
                    ]) {
                        sh '''
                            set +x
                            /opt/sonar-scanner/bin/sonar-scanner
                        '''
                    }
                }
            }
        }

        stage('Quality Gate') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    script {
                        def qualityGate = waitForQualityGate()

                        echo "Quality Gate: ${qualityGate.status}"

                        if (qualityGate.status != 'OK') {
                            error 'Quality Gate reprovado! Deploy cancelado.'
                        }
                    }
                }
            }
        }

        stage('Deploy') {
            steps {
                echo 'Realizando implantacao'

                sh '''
                    mkdir -p deploy
                    cp src/app.py deploy/app.py
                    python3 deploy/app.py
                '''

                echo 'Aplicacao implantada com sucesso'
            }
        }
    }

    post {
        success {
            echo 'Pipeline executado com sucesso!'
        }

        failure {
            echo 'Falha na execucao do pipeline!'
        }
    }
}
