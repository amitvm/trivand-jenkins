pipeline {
    agent any

    parameters {
        string(name: 'ZIP_FILE', description: 'Path to the zip file (relative to /home/ubuntu)')
        string(name: 'MAPPER_ID', description: 'Migration mapper ID')
        choice(name: 'RUN_MODE', choices: ['try-run', 'run'], description: 'Run mode (try-run = dry run, run = actual)')
    }

    environment {
        BASE_FOLDER = "/home/ubuntu"
        TEAMS_WEBHOOK = credentials('TEAMS_WEBHOOK')
    }

    stages {
        stage('Prepare') {
            steps {
                script {
                    echo "ZIP_FILE: ${params.ZIP_FILE}"
                    echo "MAPPER_ID: ${params.MAPPER_ID}"
                    echo "RUN_MODE: ${params.RUN_MODE}"
                }
            }
        }

        stage('Run Migration Script') {
            steps {
                sh """
                    chmod +x migrate.sh
                    ./migrate.sh ${params.ZIP_FILE} ${params.MAPPER_ID} --${params.RUN_MODE}
                """
            }
        }
    }

    post {
        success {
            script {
                sh """
                curl -H 'Content-Type: application/json' \
                     -d '{
                          "title": "Migration Job Successful",
                          "text": "Migration completed for **${params.ZIP_FILE}** with Mapper ID **${params.MAPPER_ID}**. Logs archived in Jenkins."
                        }' \
                     "$TEAMS_WEBHOOK"
                """
            }
        }
        failure {
            script {
                sh """
                curl -H 'Content-Type: application/json' \
                     -d '{
                          "title": "Migration Job FAILED",
                          "text": "Migration failed for **${params.ZIP_FILE}** with Mapper ID **${params.MAPPER_ID}**. Please check Jenkins logs."
                        }' \
                     "$TEAMS_WEBHOOK"
                """
            }
        }
        always {
            echo "Archiving logs..."
            archiveArtifacts artifacts: '**/*.log', followSymlinks: false, allowEmptyArchive: true
        }
    }
}