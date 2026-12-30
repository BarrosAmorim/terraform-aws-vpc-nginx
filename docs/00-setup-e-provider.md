# Bloco 0 - Preparação do ambiente, Git e Provider AWS

Antes de começar a subir qualquer recurso na AWS, organizei o repositório do zero para evitar dor de cabeça com arquivos sensíveis no Git e deixar o provider do Terraform configurado direito.

## O que eu fiz nessa etapa

Primeiro criei uma pasta nova e separada (`terraform-aws-vpc-nginx`) para reconstruir esse laboratório sem misturar com o meu projeto anterior. Depois iniciei o Git e conferi se o ambiente local estava pronto:

```bash
mkdir terraform-aws-vpc-nginx && cd terraform-aws-vpc-nginx
git init
terraform version
aws sts get-caller-identity
```

Aqui eu estava com o Terraform na versão `1.17.3` e o `aws sts get-caller-identity` respondeu normalmente com a minha conta, sem erro de autenticação.

## Configuração do `.gitignore`

Peguei como base o template oficial `Terraform.gitignore` do GitHub e adicionei `*.pem` separado no final para não correr o risco de subir chave privada SSH sem querer.

Decidi manter `*.tfvars` ignorado no `.gitignore`. Quando eu chegar na parte das variáveis, vou criar um `terraform.tfvars.example` sem dados sensíveis só para mostrar o que precisa ser preenchido. Para ter certeza de que o `.gitignore` não ia bloquear o `.example`, testei direto no terminal:

```bash
git check-ignore -v terraform.tfvars terraform.tfvars.example chave.pem
```

O comando barrou o `terraform.tfvars` e a `chave.pem`, e deixou o `terraform.tfvars.example` passar.

## Configuração do `providers.tf`

Como esse repositório vai ter só código de infraestrutura, deixei o `providers.tf` direto na raiz do projeto em vez de criar uma subpasta `terraform/`. O arquivo final ficou assim:

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  required_version = "~> 1.17.3"
}

# Configure the AWS Provider
provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = {
      Project     = "terraform-aws-vpc-nginx"
      Environment = "dev"
      ManagedBy   = "Terraform"
    }
  }
}
```

Algumas escolhas que fiz aqui:
- Escolhi a região `us-east-1` porque sai mais barato para laboratório do que São Paulo (`sa-east-1`). Em um projeto real com usuários no Brasil, faria sentido avaliar latência e LGPD antes de escolher.
- Usei `default_tags` para marcar todos os recursos automaticamente com o nome do projeto, ambiente e `ManagedBy = "Terraform"` (para sinalizar no console da AWS que não é para mexer manualmente). Deixei a tag `Name` de fora de propósito, senão VPC, subnets e EC2 ficariam todos com o mesmo nome.
- Travei as versões com `~>` para evitar atualizações que quebrem o código. Com `~> 6.0`, aceita qualquer `6.x` e bloqueia a `7.0`. Com `~> 1.17.3`, aceita correções `1.17.x` e bloqueia a `1.18.0`.

## Erros que eu tive e o que aprendi

- **Confundi o `.terraform.lock.hcl`:** no começo achei que ele tinha dados sensíveis e não deveria ir para o Git. Depois entendi que ele só guarda a versão exata e os hashes do provider para garantir que o projeto rode igual em outra máquina, então ele deve ser versionado sim (o que vai no `.gitignore` é o `.terraform.tfstate.lock.info`).
- **Abri a página errada na documentação:** procurando sobre `default_tags`, acabei caindo em `data-sources/default_tags` em vez da página principal do provider AWS.
- **Errei o lugar e a sintaxe do `default_tags`:** tentei colocar ele dentro de `required_providers` usando sinal de `=`. O `required_providers` só aceita `source` e `version`; o `default_tags` entra dentro de `provider "aws"` como um bloco, sem `=`.
- **Demorei para pegar o operador `~>`:** confundi com `>=` nas primeiras tentativas, até entender a regra prática de que só o último número da direita pode subir.

## Validação e custos

Depois de ajustar o `providers.tf`, rodei a sequência abaixo:

```bash
terraform fmt
terraform init
terraform validate
git status
```

O `terraform fmt` acertou a indentação, o `terraform init` baixou o provider da AWS e gerou o `.terraform.lock.hcl`, e o `terraform validate` retornou `Success! The configuration is valid.`. No `git status`, a pasta `.terraform/` ficou ignorada e apareceram apenas `.gitignore`, `.terraform.lock.hcl` e `providers.tf`.

Nessa etapa o custo na AWS foi **$0,00**, já que nenhum recurso foi criado ainda.

## Referências que consultei
- [Documentação do Provider AWS no Terraform Registry](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Dependency Lock File - Documentação Terraform](https://developer.hashicorp.com/terraform/language/files/dependency-lock)
- [Terraform.gitignore oficial no GitHub](https://github.com/github/gitignore/blob/main/Terraform.gitignore)