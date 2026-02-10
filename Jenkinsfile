pipeline {
  agent any

  environment {
    REGISTRY = "localhost:5000"
    IMAGE    = "devops-lab/hello"
  }

  stages {
    stage('Checkout') {
      steps { checkout scm }
    }

    stage('Build') {
      steps {
        sh '''
          set -eux
          docker version
          TAG="$(git rev-parse --short=7 HEAD)-${BUILD_NUMBER}"
          echo "TAG=${TAG}" > .tag
          docker build -t ${REGISTRY}/${IMAGE}:${TAG} -f app/hello/Dockerfile app/hello
        '''
      }
    }

    stage('Push') {
      steps {
        sh '''
          set -eux
          TAG="$(cut -d= -f2 .tag)"
          docker push ${REGISTRY}/${IMAGE}:${TAG}
        '''
      }
    }

    stage('Smoke Test') {
      steps {
        sh '''
          set -eux
          TAG="$(cut -d= -f2 .tag)"
          docker rm -f hello-test >/dev/null 2>&1 || true
          docker run -d --name hello-test -p 18080:80 ${REGISTRY}/${IMAGE}:${TAG}
          sleep 2
          curl -fsS http://host.docker.internal:18080 | head -n 20
        '''
      }
    }
  }

  post {
    always {
      sh 'docker rm -f hello-test >/dev/null 2>&1 || true'
    }
  }
}
