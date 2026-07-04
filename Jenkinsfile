// ─────────────────────────────────────────────────────────────────────────────
// Jenkinsfile — ABC Technologies Website CI/CD Pipeline
// Declarative Pipeline
// Stages: Checkout → Validate → Docker Build → Stop Old → Deploy → Smoke Test
// ─────────────────────────────────────────────────────────────────────────────

pipeline {

    agent any

    environment {
        IMAGE_NAME      = 'abc-technologies'
        CONTAINER_NAME  = 'abc-website'
        APP_PORT        = '8080'
        // Optional: Docker Hub credentials ID (configure in Jenkins Credentials)
        DOCKER_HUB_USER = 'your-dockerhub-username'
        DOCKER_CREDS_ID = 'dockerhub-credentials'
    }

    options {
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timeout(time: 20, unit: 'MINUTES')
        disableConcurrentBuilds()
    }

    stages {

        // ── Stage 1: Checkout ─────────────────────────────────────────────
        stage('Checkout') {
            steps {
                echo "╔══════════════════════════════════════════════╗"
                echo "║  Stage 1: Checkout source code               ║"
                echo "╚══════════════════════════════════════════════╝"
                checkout scm
                sh 'echo "Branch: $GIT_BRANCH | Commit: $GIT_COMMIT"'
            }
        }

        // ── Stage 2: Validate ─────────────────────────────────────────────
        stage('Validate') {
            steps {
                echo "╔══════════════════════════════════════════════╗"
                echo "║  Stage 2: Validate project structure         ║"
                echo "╚══════════════════════════════════════════════╝"
                sh '''
                    echo "=== Checking required HTML files ==="
                    MISSING=0
                    for f in index.html about.html services.html careers.html contact.html gallery.html; do
                        if [ -f "$f" ]; then
                            echo "✓ $f found"
                        else
                            echo "✗ $f MISSING"
                            MISSING=1
                        fi
                    done

                    echo ""
                    echo "=== Checking supporting files ==="
                    test -f Dockerfile  && echo "✓ Dockerfile found"   || { echo "✗ Dockerfile missing"; MISSING=1; }
                    test -f nginx.conf  && echo "✓ nginx.conf found"   || { echo "✗ nginx.conf missing"; MISSING=1; }
                    test -f css/style.css && echo "✓ css/style.css found" || echo "⚠ css/style.css not found (optional)"
                    test -f js/main.js    && echo "✓ js/main.js found"    || echo "⚠ js/main.js not found (optional)"

                    if [ $MISSING -eq 1 ]; then
                        echo ""
                        echo "ERROR: Required files are missing. Aborting build."
                        exit 1
                    fi

                    echo ""
                    echo "=== Validating HTML syntax (basic check) ==="
                    for f in index.html about.html services.html careers.html contact.html gallery.html; do
                        if grep -q "</html>" "$f"; then
                            echo "✓ $f has closing </html> tag"
                        else
                            echo "⚠ $f may be malformed (no closing </html> tag)"
                        fi
                    done

                    echo ""
                    echo "All validation checks passed."
                '''
            }
        }

        // ── Stage 3: Build Docker Image ───────────────────────────────────
        stage('Build Docker Image') {
            steps {
                echo "╔══════════════════════════════════════════════╗"
                echo "║  Stage 3: Build Docker Image                 ║"
                echo "╚══════════════════════════════════════════════╝"
                sh """
                    echo "Building image: ${IMAGE_NAME}:${BUILD_NUMBER}"
                    docker build \\
                        --tag ${IMAGE_NAME}:${BUILD_NUMBER} \\
                        --tag ${IMAGE_NAME}:latest \\
                        --label "build.number=${BUILD_NUMBER}" \\
                        --label "build.timestamp=\$(date -u +%Y-%m-%dT%H:%M:%SZ)" \\
                        --label "git.commit=${GIT_COMMIT}" \\
                        .
                    echo ""
                    echo "=== Image Details ==="
                    docker image inspect ${IMAGE_NAME}:${BUILD_NUMBER} --format '{{.Id}} | Size: {{.Size}} bytes'
                """
            }
        }

        // ── Stage 4 (Optional): Push to Docker Hub ────────────────────────
        // Uncomment this stage if you have Docker Hub configured
        /*
        stage('Push to Docker Hub') {
            steps {
                echo "╔══════════════════════════════════════════════╗"
                echo "║  Stage 4: Push to Docker Hub                 ║"
                echo "╚══════════════════════════════════════════════╝"
                withCredentials([usernamePassword(
                    credentialsId: env.DOCKER_CREDS_ID,
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    sh """
                        echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin
                        docker tag ${IMAGE_NAME}:${BUILD_NUMBER} ${DOCKER_HUB_USER}/${IMAGE_NAME}:${BUILD_NUMBER}
                        docker tag ${IMAGE_NAME}:${BUILD_NUMBER} ${DOCKER_HUB_USER}/${IMAGE_NAME}:latest
                        docker push ${DOCKER_HUB_USER}/${IMAGE_NAME}:${BUILD_NUMBER}
                        docker push ${DOCKER_HUB_USER}/${IMAGE_NAME}:latest
                        docker logout
                        echo "✓ Pushed to Docker Hub: ${DOCKER_HUB_USER}/${IMAGE_NAME}:${BUILD_NUMBER}"
                    """
                }
            }
        }
        */

        // ── Stage 4: Stop Old Container ───────────────────────────────────
        stage('Stop Old Container') {
            steps {
                echo "╔══════════════════════════════════════════════╗"
                echo "║  Stage 4: Stop & Remove Old Container        ║"
                echo "╚══════════════════════════════════════════════╝"
                sh """
                    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}\$"; then
                        echo "Stopping container: ${CONTAINER_NAME}"
                        docker stop ${CONTAINER_NAME} || true
                        docker rm   ${CONTAINER_NAME} || true
                        echo "✓ Old container removed."
                    else
                        echo "No existing container named ${CONTAINER_NAME}. Skipping."
                    fi
                """
            }
        }

        // ── Stage 5: Deploy Container ─────────────────────────────────────
        stage('Deploy Container') {
            steps {
                echo "╔══════════════════════════════════════════════╗"
                echo "║  Stage 5: Deploy New Container               ║"
                echo "╚══════════════════════════════════════════════╝"
                sh """
                    echo "Deploying ${IMAGE_NAME}:${BUILD_NUMBER} on port ${APP_PORT}"
                    docker run -d \\
                        --name ${CONTAINER_NAME} \\
                        --restart unless-stopped \\
                        -p ${APP_PORT}:80 \\
                        --label "deployed.by=jenkins" \\
                        --label "build.number=${BUILD_NUMBER}" \\
                        ${IMAGE_NAME}:${BUILD_NUMBER}

                    echo ""
                    echo "=== Running Containers ==="
                    docker ps --filter "name=${CONTAINER_NAME}" --format "table {{.Names}}\\t{{.Image}}\\t{{.Status}}\\t{{.Ports}}"
                """
            }
        }

        // ── Stage 6: Smoke Test ───────────────────────────────────────────
        stage('Smoke Test') {
            steps {
                echo "╔══════════════════════════════════════════════╗"
                echo "║  Stage 6: Smoke Test                         ║"
                echo "╚══════════════════════════════════════════════╝"
                sh """
                    echo "Waiting for container to be ready..."
                    sleep 8

                    # Get container IP since localhost inside Jenkins container is Jenkins itself
                    CONTAINER_IP=\$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' ${CONTAINER_NAME})
                    echo "Container IP: \$CONTAINER_IP"

                    echo ""
                    echo "=== HTTP Status Checks ==="
                    PASS=0
                    for PAGE in index.html about.html services.html careers.html contact.html gallery.html; do
                        STATUS=\$(curl -s -o /dev/null -w "%{http_code}" http://\$CONTAINER_IP:80/\$PAGE)
                        if [ "\$STATUS" = "200" ]; then
                            echo "✓ /\$PAGE — HTTP \$STATUS"
                        else
                            echo "✗ /\$PAGE — HTTP \$STATUS (FAILED)"
                            PASS=1
                        fi
                    done

                    echo ""
                    echo "=== Health Endpoint Check ==="
                    HEALTH=\$(curl -s http://\$CONTAINER_IP:80/health)
                    echo "Response: \$HEALTH"

                    echo ""
                    echo "=== Nginx Status Check ==="
                    NGINX_STATUS=\$(curl -s http://\$CONTAINER_IP:80/nginx_status 2>/dev/null || echo "nginx_status not accessible from external (expected)")
                    echo "\$NGINX_STATUS"

                    if [ \$PASS -eq 0 ]; then
                        echo ""
                        echo "✓ All smoke tests PASSED. Site is live at http://localhost:${APP_PORT}"
                    else
                        echo ""
                        echo "✗ One or more smoke tests FAILED. Check logs."
                        exit 1
                    fi
                """
            }
        }

        // ── Stage 7: Deploy to Kubernetes (optional) ──────────────────────
        // Uncomment if kubectl is configured on the Jenkins agent
        /*
        stage('Deploy to Kubernetes') {
            steps {
                echo "╔══════════════════════════════════════════════╗"
                echo "║  Stage 7: Deploy to Kubernetes               ║"
                echo "╚══════════════════════════════════════════════╝"
                sh """
                    kubectl apply -f kubernetes/configmap.yaml
                    kubectl apply -f kubernetes/deployment.yaml
                    kubectl apply -f kubernetes/service.yaml
                    kubectl rollout status deployment/abc-technologies --timeout=120s
                    echo "✓ Kubernetes deployment successful"
                    kubectl get pods -l app=abc-technologies
                    kubectl get svc abc-technologies-service
                """
            }
        }
        */

    }

    post {
        success {
            echo "╔══════════════════════════════════════════════════════╗"
            echo "║  ✓ PIPELINE SUCCESS                                  ║"
            echo "║  Site deployed at http://localhost:${APP_PORT}       ║"
            echo "╚══════════════════════════════════════════════════════╝"
        }
        failure {
            echo "╔══════════════════════════════════════════════════════╗"
            echo "║  ✗ PIPELINE FAILED — Check console output            ║"
            echo "╚══════════════════════════════════════════════════════╝"
        }
        always {
            echo "=== Cleaning Up Dangling Docker Images ==="
            sh "docker image prune -f || true"
        }
    }
}
