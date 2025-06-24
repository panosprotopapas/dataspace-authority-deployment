# Deploy UFDS Admin Components

1. Run `setup-deployment.sh`. During this you will need to provide an "admin" participant-id (connector-id).
2. Create the necessary public routes for the DAPS, logging-house-server, and vocabulary-hub deployments. See the `nginx.cong` that will be created as an example for an Nginx setup on how to achieve this.
3. Create two docker volumes for the vocabulary hub, named _sth-app-data_ and _sth-db-data_, using `docker volume create sth-app-data` and `docker volume create sth-db-data`. This will ensure your setting there will be persistent.
4. `docker compose up -d`. At this point, it is normal for both the logging-house-server and the oauth2proxy containers to fail starting up.
5. Once the vocabulary hub is up and running, run `docker compose run --rm installer` in order to initialise it.
6. In the ansible-playbooks directory run the `setup-daps-and-new-connectors` playbook for the participant-ids you need to create. _Note: If you need to be able to query the Logging House Server as an admin, you must run this for the participant-id you defined as admin in the previous step._ After running this playbook for at least one participant both containers should stop restarting and start up (after 1-2 minutes).
7. `docker compose down` and `docker compose up -d` once again, so that the Logging House Server can start up properly. _Note: It will still produce the same errors until Keycloak has started, but these should disappear aftewards._
8. Using the files that will be crated for the admin participant, and the participant-deployment repository, deploy your connectors and related components. See the documentation in that repository for further information.
