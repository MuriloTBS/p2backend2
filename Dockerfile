FROM php:8.3-apache

# 1. Instala dependências do sistema e limpa o cache para reduzir o tamanho da imagem
RUN apt-get update && apt-get install -y \
    libzip-dev \
    zip \
    unzip \
    git \
    curl \
    libonig-dev \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# 2. Instala extensões do PHP
# 'mbstring', 'exif', 'pcntl', 'bcmath' e 'opcache' são recomendados para Laravel
RUN docker-php-ext-install pdo_mysql zip mbstring exif pcntl bcmath opcache

# Habilita o módulo de reescrita do Apache
RUN a2enmod rewrite

# Configura a pasta raiz do Apache para a pasta 'public' do Laravel
ENV APACHE_DOCUMENT_ROOT /var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf

# Instala o Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Define o diretório de trabalho
WORKDIR /var/www/html

# 3. Sugestão: Copiar os arquivos da aplicação (se não for usar apenas volumes)
# COPY . .

# 4. Importante: Ajustar permissões (Caso copie os arquivos na build)
# O usuário do Apache (www-data) precisa escrever em storage e bootstrap/cache
# RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

CMD ["apache2-foreground"]