FROM ruby:3.3.0

# Install dependencies
RUN apt-get update -qq && apt-get install -y \
  nodejs \
  postgresql-client \
  npm \
  && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy Gemfile and Gemfile.lock
COPY Gemfile Gemfile.lock ./

# Install gems
RUN bundle install

# Copy package files
COPY package.json package-lock.json* ./

# Install Node packages
RUN npm install

# Copy the rest of the application
COPY . .

# Copy entrypoint script
COPY docker-entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/docker-entrypoint.sh

# Expose port 3000
EXPOSE 3000

ENTRYPOINT ["docker-entrypoint.sh"]

# Start the server
CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0"]
