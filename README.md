# Kanboard em Docker

Projeto Final de Sistemas Distribuídos: containerização do [Kanboard](https://github.com/kanboard/kanboard),
um sistema de gerenciamento de projetos com quadros Kanban, feito em PHP.

**Aluna:** Lusiane

A imagem é construída a partir da imagem oficial `php:8.4-apache` e do código-fonte original do
Kanboard v1.2.58. Nenhuma imagem pronta da aplicação é usada.

## Requisitos

- Docker
- Git
- Internet na primeira construção, para baixar a imagem base

Não é preciso instalar PHP, Apache nem banco de dados.

## Como executar

**1. Baixar o projeto**

```bash
git clone https://github.com/lusianelima/kanboard-docker.git
cd kanboard-docker
```

**2. Construir a imagem** (leva alguns minutos na primeira vez)

```bash
docker build -t kanboard-sd:1.0 .
```

**3. Criar e iniciar o container**

```bash
docker run -d --name kanboard -p 8080:80 -v kanboard_data:/var/www/html/data kanboard-sd:1.0
```

**4. Acessar** http://localhost:8080

- Usuário: `admin`
- Senha: `admin`

Essa é a senha padrão do Kanboard. Troque-a se for usar a aplicação fora de um teste.

Para corrigir o horário, vá em *Settings → Application settings → Timezone* e escolha `America/Sao_Paulo`.

## Comandos úteis

| Comando | O que faz |
|---|---|
| `docker ps` | Mostra os containers em execução |
| `docker logs kanboard` | Mostra as mensagens do Apache |
| `docker stop kanboard` | Para o container |
| `docker start kanboard` | Inicia o container de novo |
| `docker rm -f kanboard` | Apaga o container, mas mantém os dados |
| `docker volume rm kanboard_data` | Apaga os dados **definitivamente** (só depois de apagar o container) |

Se a porta 8080 já estiver em uso, troque o primeiro número, por exemplo `-p 8081:80`, e acesse
http://localhost:8081.

## Estrutura do repositório

| Arquivo ou pasta | Conteúdo |
|---|---|
| `Dockerfile` | Receita da imagem, com comentários |
| `.dockerignore` | O que não deve ser copiado para a imagem |
| `kanboard/` | Código-fonte original do Kanboard v1.2.58 |
| `RELATORIO.md` | Mini-relatório técnico com as 4 etapas |
| `prints/` | Capturas de tela |

O `Dockerfile` que está dentro de `kanboard/` é dos autores originais e **não** é usado neste projeto.

## Licença

O Kanboard é distribuído sob a licença MIT (veja `kanboard/LICENSE`).
