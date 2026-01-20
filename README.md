# JC Geocode

This application allows users to sign up with their email, password, and an address. Upon signing up, the app geocodes the provided address and displays additional information about the location.

## Running the Application

### Using Docker

1. Ensure Docker and Docker Compose are installed.
2. Optional: Create a `.env` file in the root directory with the following content:
   ```
   POSTGRES_PASSWORD=<password>
   POSTGRES_DB=<database_name>
   ```
3. Run `docker compose run --rm web bin/rails credentials:edit` to generate rails secrets
4. Run `docker compose up` to start the application.

### Running as a Rails 8 App

1. Ensure Ruby and Rails 8 are installed.
2. Install dependencies: `bundle install`
3. Set up the database: `rails db:create db:migrate`
4. Start the server: `rails server`

## Attribution

This app uses geodata provided by [OpenStreetMap](https://www.openstreetmap.org/) and [Esri](https://www.esri.com/).
