pipeline {
    agent any

    parameters {
        string(name: 'ZIP_FILE', description: 'Path to the zip file (relative to /home/ubuntu)')
        string(name: 'MAPPER_ID', description: 'Migration mapper ID')
        choice(name: 'RUN_MODE', choices: ['try-run', 'run'], description: 'Run mode (try-run = dry run, run = actual)')
    }

    environment {
        BASE_FOLDER = "/home/ubuntu"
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
        always {
            echo "Archiving logs..."
            // Archive logs if your script writes them in LEGACY_IMPORTS folder
            archiveArtifacts artifacts: '**/*.log', followSymlinks: false, allowEmptyArchive: true
        }
        failure {
            echo "Migration failed. Check the logs in Jenkins."
        }
        success {
            echo "Migration completed successfully!"
        }
    }
}
