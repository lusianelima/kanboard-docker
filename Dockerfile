# Dockerfile do Kanboard v1.2.58 - Projeto Final de Sistemas Distribuídos

# FROM: define a imagem base, o ponto de partida da nossa imagem.
# A php:8.4-apache é a imagem oficial do PHP: traz Linux (Debian), PHP 8.4 e o
# servidor web Apache, mas NÃO traz o Kanboard. Das extensões que ele exige,
# só falta a "gd"; as outras (pdo_sqlite, mbstring, openssl, dom...) já vêm nela.
FROM php:8.4-apache

# RUN: executa comandos durante a construção da imagem (docker build).
# Aqui instalamos a extensão "gd", que o Kanboard usa para tratar imagens:
#   apt-get update / install  -> baixa as bibliotecas de PNG, JPEG e fontes
#   docker-php-ext-configure  -> diz para a gd usar JPEG e FreeType
#   docker-php-ext-install    -> compila e ativa a gd (na Etapa 1 era no php.ini)
#   rm -rf /var/lib/apt/lists -> apaga a lista de pacotes, para a imagem ficar menor
# O "&&" só continua se o comando anterior deu certo, e juntar tudo em um único
# RUN gera uma camada só. A "\" apenas continua o comando na linha de baixo.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        libpng-dev \
        libjpeg62-turbo-dev \
        libfreetype-dev \
    && docker-php-ext-configure gd --with-jpeg --with-freetype \
    && docker-php-ext-install gd \
    && rm -rf /var/lib/apt/lists/*

# Ativa o módulo "rewrite" do Apache, usado pelo arquivo .htaccess do Kanboard
# para ter endereços mais curtos (ex.: /dashboard).
RUN a2enmod rewrite

# Usa o modelo de php.ini para produção que já vem na imagem base. Entre outras
# coisas, ele evita mostrar detalhes de erros do PHP para quem acessa o site.
RUN cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"

# WORKDIR: define o diretório de trabalho dentro do container.
# /var/www/html é a pasta que o Apache desta imagem publica na web.
WORKDIR /var/www/html

# COPY: copia o código original do Kanboard do computador para a imagem.
# "kanboard/" é a origem e "./" é o destino (o WORKDIR acima).
# --chown entrega os arquivos ao usuário www-data, que é quem roda o Apache: ele
# precisa poder gravar na pasta data/, onde ficam o banco SQLite e os anexos.
# O arquivo .dockerignore define o que NÃO deve ser copiado.
COPY --chown=www-data:www-data kanboard/ ./

# EXPOSE: documenta que a aplicação escuta na porta 80 dentro do container.
# Não abre a porta sozinho: quem faz isso é o "-p 8080:80" do docker run.
EXPOSE 80

# CMD: comando executado quando o container inicia. Ele liga o Apache em primeiro
# plano (foreground), porque o container para quando o processo principal termina.
CMD ["apache2-foreground"]
