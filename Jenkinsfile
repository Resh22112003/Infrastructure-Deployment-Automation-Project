pipeline {
    agent { label 'linux-agent' }
    stages {
        stage('Read file') {
            steps {
                sh 'cat Hello.txt'
            }
        }
    }
}
