set -eu
read -r -s -p "Contraseña local para Jenkins: " JENKINS_PASSWORD
printf '\n'
GITLAB_READ_USERNAME=oauth2
read -r -s -p "Token de solo lectura del proyecto: " GITLAB_READ_TOKEN
printf '\n'
export JENKINS_PASSWORD
export GITLAB_READ_USERNAME GITLAB_READ_TOKEN

docker run -d --name jenkins-catalogo --rm -m 1g \
  --network gitlab-lab \
  -p 127.0.0.1:8080:8080 \
  -e JAVA_OPTS=-Djenkins.install.runSetupWizard=false \
  -e JENKINS_PASSWORD \
  -e GITLAB_READ_USERNAME \
  -e GITLAB_READ_TOKEN \
  -e CASC_JENKINS_CONFIG=/var/jenkins_home/casc.yaml \
  -v "$PWD/jenkins/jenkins.yaml":/var/jenkins_home/casc.yaml:ro \
  -v "$PWD/jenkins/plugins.txt":/tmp/plugins.txt:ro \
  --entrypoint /bin/bash jenkins/jenkins:lts-jdk21 \
  -c 'jenkins-plugin-cli --plugin-file /tmp/plugins.txt && exec /usr/local/bin/jenkins.sh'

docker exec --user root jenkins-catalogo sh -c \
  'apt-get update -qq && apt-get install -y --no-install-recommends python3 python3-venv && rm -rf /var/lib/apt/lists/*'
