# Mini-relatório técnico — Containerização do Kanboard

**Disciplina:** Sistemas Distribuídos — Projeto Final
**Aluna:** Lusiane Alexandre
**Aplicação:** Kanboard v1.2.58

---

## Etapa 1 — Análise e execução da aplicação original

### 1.1 Identificação da aplicação

| Item | Descrição |
|---|---|
| Nome | Kanboard |
| Finalidade | Gerenciamento de projetos com quadros Kanban (colunas, tarefas, usuários, comentários, anexos) |
| Repositório original | https://github.com/kanboard/kanboard |
| Versão usada | v1.2.58 (última release estável) |
| Licença | MIT |

### 1.2 Linguagens, frameworks e dependências

- **Linguagem:** PHP (exige PHP **8.1 ou superior**, conforme `composer.json`).
- **Framework:** não usa framework grande (Laravel, Symfony completo etc.). Tem um núcleo próprio,
  com algumas bibliotecas: `pimple/pimple` (injeção de dependência), `symfony/console` (linha de comando),
  `PicoDb` (acesso ao banco), `Parsedown` (Markdown), entre outras.
- **Dependências PHP (Composer):** já vêm prontas na pasta `vendor/` do repositório,
  então **não foi necessário rodar `composer install`**.
- **Extensões PHP exigidas:** `pdo_sqlite` (banco), `gd` (imagens), `mbstring`, `openssl`,
  `dom`, `simplexml`, `xml`, `ctype`, `filter`, `session`, `json`, `hash`.
- **Banco de dados:** SQLite por padrão (um arquivo em `data/db.sqlite`). Também suporta MySQL e PostgreSQL,
  mas não foram necessários.
- **Servidor web:** qualquer um que rode PHP (Apache, Nginx, ou o servidor embutido do PHP).

> Observação: o repositório original já traz um `Dockerfile` e uma pasta `docker/` feitos pelos autores.
> Eles **não** foram usados neste trabalho — o Dockerfile entregue foi escrito do zero.

### 1.3 Processo de instalação nativa (Windows, sem Docker)

**Ambiente:** Windows 11, PowerShell, Git já instalado.

**Escolha da forma de instalação:** a ideia inicial era usar o XAMPP (Apache + PHP + MySQL), mas:

- a instalação de XAMPP que existia no PC estava **quebrada**: a pasta `C:\xampp` só tinha o `phpMyAdmin`,
  sem o `php.exe` (resto de uma instalação antiga). Por isso o Composer instalado também não funcionava;
- o XAMPP completo ocupa ~800 MB e traz Apache e MySQL, que o Kanboard **não precisa** (ele usa SQLite e
  roda no servidor web embutido do próprio PHP). Como o disco tinha pouco espaço livre, isso pesou.

Por isso a opção foi o **PHP portátil para Windows** (um `.zip` de ~30 MB), sem instalador:

1. Clonar o código original na versão estável `v1.2.58`.
2. Baixar o PHP 8.4 (NTS, x64) em https://windows.php.net/download e extrair em `C:\php`.
3. Colocar o PHP no `PATH` da sessão do PowerShell.
4. Criar o `php.ini` a partir do modelo `php.ini-development`.
5. Editar o `php.ini` à mão para ativar as extensões exigidas.
6. Subir o servidor embutido do PHP dentro da pasta do Kanboard e acessar pelo navegador.
7. Entrar com o usuário padrão `admin` / `admin`, criar um projeto e tarefas.

Versão do PHP obtida: **PHP 8.4.28 (cli) NTS Visual C++ 2022 x64**.

No primeiro acesso o próprio Kanboard criou o banco SQLite em `kanboard/data/db.sqlite`;
não foi preciso criar banco nem rodar migrações manualmente.

### 1.4 Comandos utilizados

```powershell
# Entrar na pasta do projeto
cd "C:\Users\lusia\OneDrive\Documentos\SD - N2\kanboard-docker"

# Baixar o código original, só a versão estável, sem histórico (economiza espaço)
git clone --depth 1 --branch v1.2.58 https://github.com/kanboard/kanboard.git kanboard

# Extrair o PHP portátil baixado do site oficial
Expand-Archive "$HOME\Downloads\php-8.4.*-nts-Win32-vs17-x64.zip" -DestinationPath C:\php

# Colocar o PHP no PATH (só vale para a janela atual do PowerShell)
$env:Path = "C:\php;$env:Path"
php -v

# Criar o arquivo de configuração a partir do modelo
Copy-Item C:\php\php.ini-development C:\php\php.ini
notepad C:\php\php.ini

# Conferir as extensões carregadas
php -m

# Subir o Kanboard no servidor embutido do PHP
cd kanboard
php -S localhost:8080
```

Linhas alteradas no `C:\php\php.ini` (removido o `;` do início de cada uma):

```ini
extension_dir = "ext"
extension=gd
extension=mbstring
extension=openssl
extension=pdo_sqlite
date.timezone = America/Sao_Paulo
```

Acesso: http://localhost:8080 — usuário `admin`, senha `admin`.

### 1.5 Problemas encontrados e "gambiarras"

| # | Problema | Causa | Solução |
|---|---|---|---|
| 1 | XAMPP existente não tinha PHP; `composer` não rodava | Instalação antiga incompleta (só sobrou o `phpMyAdmin`) | Usar o PHP portátil em `C:\php` em vez de reinstalar o XAMPP |
| 2 | O PHP baixado não vem configurado: não existe `php.ini`, e as extensões que o Kanboard exige (`gd`, `mbstring`, `openssl`, `pdo_sqlite`) vêm desligadas | O zip do PHP para Windows traz só modelos (`php.ini-development` / `php.ini-production`) | Copiar o modelo para `php.ini` e descomentar à mão as linhas `extension_dir` e `extension=...` |
| 3 | Descobrir **quais** extensões ativar | Não há instalador que avise; é preciso ler o `composer.json` (seção `require`, itens `ext-*`) e a documentação | Conferir com `php -m` se todas as extensões aparecem |
| 4 | O PHP não fica disponível em outras janelas | O `PATH` foi alterado só na sessão atual (`$env:Path`) | Repetir o comando a cada nova janela (ou adicionar no PATH do sistema) |
| 5 | Datas do Kanboard 3 horas adiantadas (tarefa criada às 21:39 aparecia como 00:39 do dia seguinte) | O Kanboard guarda o próprio fuso no banco (opção `application_timezone`, padrão **UTC**) e ignora o do PHP | A 1ª tentativa, `date.timezone` no `php.ini`, **não resolve**. O ajuste correto é na tela *Settings → Application settings → Timezone* |
| 6 | Formulário "New project" deu erro *"This value must be alphanumeric"* | Campo **Identifier** só aceita letras e números (sem espaços/acentos) | Deixar o Identifier vazio (é opcional) |

**Resumo da experiência:** a aplicação em si é simples, mas foi preciso entender várias coisas fora do
Kanboard: o que é a versão NTS do PHP, como funciona o `php.ini`, quais extensões ativar, onde
fica o banco e por que as datas estavam erradas. Tudo isso ficou configurado **só neste PC**, à mão, e
teria que ser repetido em qualquer outra máquina.

### 1.6 Captura de tela

Kanboard rodando nativamente no Windows (servidor embutido do PHP, `localhost:8080`), sem Docker:

![Kanboard rodando sem Docker](prints/etapa1-nativo.png)

---

## Etapa 2 — Containerização da aplicação

### 2.1 Ambiente usado para o Docker

O PC tem só 3,8 GB de RAM e pouco disco livre, e o Docker Desktop exigiria instalar também o WSL2.
Por isso o Docker foi instalado em uma máquina virtual leve:

- **VM:** VirtualBox, 1 GB de RAM, 2 CPUs, disco de 12 GB.
- **Sistema:** Debian 13 sem interface gráfica, acessado por SSH a partir do PowerShell.
- **Redirecionamento de portas (NAT):** 2222 → 22 (SSH) e 8080 → 8080 (Kanboard).

```bash
# Na VM: instalar o Docker e permitir usá-lo sem sudo
sudo apt update
sudo apt install -y docker.io docker-cli docker-buildx
sudo usermod -aG docker $USER
```

```powershell
# No Windows: copiar o projeto para a VM por SSH
scp -P 2222 -r "C:\Users\lusia\OneDrive\Documentos\SD - N2\kanboard-docker" lusiane@localhost:~/
```

### 2.2 Dockerfile

O arquivo completo e comentado está em [Dockerfile](Dockerfile). Resumo das instruções:

| Instrução | Finalidade |
|---|---|
| `FROM php:8.4-apache` | Imagem base: Debian + PHP 8.4 + Apache, sem o Kanboard |
| `RUN apt-get ... docker-php-ext-install gd` | Instala as bibliotecas de imagem e compila a extensão `gd` |
| `RUN a2enmod rewrite` | Ativa o módulo do Apache usado pelo `.htaccess` do Kanboard |
| `RUN cp ... php.ini` | Usa a configuração de produção do PHP |
| `WORKDIR /var/www/html` | Diretório de trabalho, que é a pasta publicada pelo Apache |
| `COPY --chown=www-data:www-data kanboard/ ./` | Copia o código original e dá ao Apache permissão de escrita |
| `EXPOSE 80` | Documenta a porta usada pela aplicação |
| `CMD ["apache2-foreground"]` | Inicia o Apache quando o container é executado |

O arquivo `.dockerignore` deixa fora da imagem o histórico do Git, os testes, o `Dockerfile` dos autores
e o banco criado na Etapa 1, para o container começar com um banco novo.

### 2.3 Justificativa das escolhas

- **Imagem base `php:8.4-apache`:** é a imagem oficial do PHP, na mesma versão 8.4 da Etapa 1, e já traz o
  servidor web. Ela não contém a aplicação, então respeita a regra de não usar imagem pronta do Kanboard.
- **Extensão `gd`:** é a única extensão exigida pelo Kanboard que não vem na imagem base.
- **Sem Composer:** as bibliotecas PHP já estão na pasta `vendor/` do repositório.
- **Sem MySQL/PostgreSQL:** o Kanboard usa SQLite por padrão, então basta um container.

### 2.4 Construção da imagem

```bash
cd ~/kanboard-docker
docker build -t kanboard-sd:1.0 .
docker images
```

O `-t` define o nome e a versão da imagem, e o `.` indica a pasta onde estão o Dockerfile e o código.
O Docker executou as 6 etapas do Dockerfile em **188,8 segundos**. A mais demorada foi a instalação da `gd`
(106,1 s), seguida da obtenção da imagem base (67,0 s). A imagem final ficou com **535 MB**.

![Início do docker build](prints/etapa2-build-1.png)

![Fim do docker build e docker images](prints/etapa2-build-2.png)

---

## Etapa 3 — Execução e validação

### 3.1 Execução do container

```bash
docker run -d --name kanboard -p 8080:80 -v kanboard_data:/var/www/html/data kanboard-sd:1.0
docker ps
docker logs kanboard
```

| Parte | Finalidade |
|---|---|
| `-d` | Roda o container em segundo plano |
| `--name kanboard` | Dá um nome ao container |
| `-p 8080:80` | Liga a porta 8080 da máquina à porta 80 do container |
| `-v kanboard_data:/var/www/html/data` | Guarda o banco e os anexos em um volume, fora do container |

Caminho do acesso: navegador no Windows (8080) → VM (8080) → container (80).

### 3.2 Verificação do funcionamento

- `docker ps` mostrou o container com status **Up** e a porta `8080->80/tcp`.
- `docker logs` mostrou o Apache 2.4.71 com PHP 8.4.28 iniciado normalmente.
- Login, criação de projeto e criação de tarefas funcionaram em http://localhost:8080.
- O container começou com um banco novo, sem os dados da Etapa 1.
- O acesso direto a `/data/db.sqlite` retornou **403 (proibido)**: o `.htaccess` protege o banco.

**Persistência dos dados:** o container foi apagado com `docker rm -f kanboard` e criado de novo com o mesmo
volume. O projeto e as tarefas continuaram lá, porque ficam no volume `kanboard_data`, e não no container.

### 3.3 Problemas encontrados e soluções

| # | Problema | Causa | Solução |
|---|---|---|---|
| 1 | Docker Desktop inviável no PC | 3,8 GB de RAM, WSL2 não instalado e pouco disco | Usar o Docker em uma VM Debian leve |
| 2 | `comando não encontrado` ao colar o `docker run` | O terminal inseriu caracteres invisíveis (`^[[200~`) antes do comando | Rodar o comando de novo, sem esses caracteres |
| 3 | Aviso `AH00558 ... ServerName` nos logs | O Apache não tem um nome de domínio configurado | Nenhuma ação: o aviso não afeta o funcionamento |

### 3.4 Captura de tela

Kanboard rodando no container, com o `docker ps` ao lado:

![Kanboard rodando no container](prints/etapa3-container.png)

### 3.5 Comparação: execução convencional x Docker

| Aspecto | Convencional (Etapa 1) | Docker (Etapas 2 e 3) |
|---|---|---|
| Instalação do PHP | Baixar o zip, extrair e ajustar o `PATH` | Já vem na imagem base |
| Extensões | Ativadas à mão no `php.ini` | Definidas no Dockerfile |
| Servidor web | Servidor embutido do PHP, próprio para desenvolvimento | Apache |
| Endereços | `/?controller=BoardViewController&action=...` | Curtos, como `/board/1`, graças ao `mod_rewrite` |
| Execução | Ocupa o terminal e para quando ele é fechado | Roda em segundo plano |
| Repetir em outra máquina | Refazer todos os passos | `docker build` e `docker run` |
| Desvantagem | Configuração manual e presa a um PC | Exige o Docker instalado e uma imagem de 535 MB |

**Conclusão da etapa:** o trabalho de descobrir as dependências continuou necessário, mas foi feito uma vez
só e ficou registrado no Dockerfile.

---

## Etapa 4 — Teste em ambiente independente

### 4.1 Ambiente do teste

O teste foi feito em uma segunda máquina virtual, `teste-sd`, criada do zero só para isso:

- VirtualBox, Debian 13 sem interface gráfica, 1 GB de RAM, 2 CPUs e disco de 12 GB.
- Instalados apenas o **Docker** e o **Git**. Não foram instalados PHP, Apache nem banco de dados.
- Nenhum arquivo foi copiado do ambiente de desenvolvimento: o projeto veio do GitHub.

```bash
sudo apt update
sudo apt install -y docker.io docker-cli docker-buildx git
sudo usermod -aG docker $USER
```

### 4.2 Passos executados

Antes de começar, `docker images` mostrou a lista vazia. Depois foram seguidos os passos do README:

```bash
git clone https://github.com/lusianelima/kanboard-docker.git
cd kanboard-docker
docker build -t kanboard-sd:1.0 .
docker run -d --name kanboard -p 8080:80 -v kanboard_data:/var/www/html/data kanboard-sd:1.0
docker ps
```

### 4.3 Resultado

- A imagem foi construída sem erros e sem nenhuma alteração no projeto, com os mesmos **535 MB** da Etapa 2.
- O container ficou com status **Up**, e o Kanboard abriu em http://localhost:8080.
- O banco começou vazio, e foi possível entrar, criar um projeto e criar tarefas.

### 4.4 Evidências

VM sem nenhuma imagem e o `git clone` do repositório:

![Lista de imagens vazia e git clone](prints/etapa4-clone.png)

Fim da construção da imagem:

![Fim do docker build na VM limpa](prints/etapa4-build.png)

Kanboard rodando na VM `teste-sd`, com o `docker ps` ao lado:

![Kanboard rodando na VM limpa](prints/etapa4-container.png)

### 4.5 Conclusão

A aplicação funcionou em um ambiente novo usando apenas o Docker e os arquivos do repositório. As configurações
manuais da Etapa 1 (baixar o PHP, editar o `php.ini`, ativar extensões) não precisaram ser repetidas.
