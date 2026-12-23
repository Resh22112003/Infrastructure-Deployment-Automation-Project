pipeline {
  agent { label 'slave' }

  parameters {
    choice(name: 'ACTION', choices: ['apply', 'destroy'], description: 'Create or delete')
  }

  stages {
    stage('Terraform Init') {
      steps {
        sh 'terraform -chdir=terraform init -input=false'
      }
    }

    stage('Terraform Apply') {
      when { expression { params.ACTION != 'destroy' } }
      steps {
        sh 'terraform -chdir=terraform apply -auto-approve -input=false'
      }
    }

    stage('Ansible') {
      when { expression { params.ACTION != 'destroy' } }
      steps {
        withCredentials([sshUserPrivateKey(credentialsId: 'web-key', keyFileVariable: 'KEY', usernameVariable: 'SSH_USER')]) {
          sh '''
            IP=$(terraform -chdir=terraform output -raw web_public_ip)
            export ANSIBLE_HOST_KEY_CHECKING=False
            ansible all -i "$IP," -u "$SSH_USER" --private-key "$KEY" -m wait_for_connection -a "timeout=300"
            ansible-playbook -i "$IP," -u "$SSH_USER" --private-key "$KEY" ansible/playbook.yml
          '''
        }
      }
    }

    stage('Terraform Destroy') {
      when { expression { params.ACTION == 'destroy' } }
      steps {
        sh 'terraform -chdir=terraform destroy -auto-approve -input=false'
      }
    }
  }
}
