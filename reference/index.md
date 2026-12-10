# Package index

## Search and retrieve publications

Functions for searching and retrieving publication records

- [`nva_search()`](https://capro.dev/nva/reference/nva_search.md) :
  Search NVA publications
- [`nva_search_export()`](https://capro.dev/nva/reference/nva_search_export.md)
  : Export search results as a table
- [`nva_search_customer()`](https://capro.dev/nva/reference/nva_search_customer.md)
  : Search customer resources
- [`nva_search_tickets()`](https://capro.dev/nva/reference/nva_search_tickets.md)
  : Search tickets
- [`nva_publication()`](https://capro.dev/nva/reference/nva_publication.md)
  : Get a publication by identifier
- [`nva_publication_create()`](https://capro.dev/nva/reference/nva_publication_create.md)
  : Create a new publication
- [`nva_publication_filelink()`](https://capro.dev/nva/reference/nva_publication_filelink.md)
  : Get a presigned download link for a publication file

## File uploads

Multi-part file upload workflow

- [`nva_upload_create()`](https://capro.dev/nva/reference/nva_upload_create.md)
  : Initiate a multi-part file upload
- [`nva_upload_prepare()`](https://capro.dev/nva/reference/nva_upload_prepare.md)
  : Prepare a file upload part
- [`nva_upload_complete()`](https://capro.dev/nva/reference/nva_upload_complete.md)
  : Complete a multi-part file upload

## Persons

Functions for searching and retrieving person records from Cristin

- [`nva_person()`](https://capro.dev/nva/reference/nva_person.md) : Get
  a person by Cristin identifier
- [`nva_persons()`](https://capro.dev/nva/reference/nva_persons.md) :
  Search for persons
- [`nva_person_preferences()`](https://capro.dev/nva/reference/nva_person_preferences.md)
  : Get person preferences
- [`nva_organization_persons()`](https://capro.dev/nva/reference/nva_organization_persons.md)
  : List persons affiliated with an organization

## Organizations

Functions for searching and retrieving organization records from Cristin

- [`nva_organization()`](https://capro.dev/nva/reference/nva_organization.md)
  : Get an organization by Cristin identifier
- [`nva_organizations()`](https://capro.dev/nva/reference/nva_organizations.md)
  : Search for organizations

## Publication channels

Look up journals, series, and publishers

- [`nva_channel()`](https://capro.dev/nva/reference/nva_channel.md) :
  Look up a publication channel
- [`nva_channels()`](https://capro.dev/nva/reference/nva_channels.md) :
  Search publication channels

## Research projects

Functions for the Cristin project register

- [`nva_projects()`](https://capro.dev/nva/reference/nva_projects.md) :
  Search research projects
- [`nva_project()`](https://capro.dev/nva/reference/nva_project.md) :
  Get a research project by Cristin identifier
- [`nva_organization_projects()`](https://capro.dev/nva/reference/nva_organization_projects.md)
  : List projects coordinated by an organization

## Institutions

Institutions registered in NVA

- [`nva_customers()`](https://capro.dev/nva/reference/nva_customers.md)
  : List institutions registered in NVA

## Authentication and diagnostics

Functions for checking authentication and package setup

- [`nva_has_auth()`](https://capro.dev/nva/reference/nva_has_auth.md) :
  Check if NVA authentication is configured
- [`nva_auth_file()`](https://capro.dev/nva/reference/nva_auth_file.md)
  : Load NVA credentials from a SIKT JSON file
- [`nva_sitrep()`](https://capro.dev/nva/reference/nva_sitrep.md) : NVA
  situation report
- [`nva_base_url()`](https://capro.dev/nva/reference/nva_base_url.md) :
  NVA API base URL
- [`nva_req()`](https://capro.dev/nva/reference/nva_req.md) : Build a
  base NVA API request
- [`nva_req_write()`](https://capro.dev/nva/reference/nva_req_write.md)
  : Build a base NVA API request for a write endpoint
