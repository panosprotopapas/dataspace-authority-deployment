# Deploy UFDS Admin Components

1. Run `setup-deployment.sh`. During this you will need to provide an "admin" participant-id (connector-id).
2. Create the necessary public routes for the DAPS and logging-house-server deployments. See the `nginx.cong` that will be created as an example for an Nginx setup on how to achieve this.
3. `docker compose up -d`. At this point, it is normal for the logging-house-server to fail to start.
4. In the ansible-playbooks directory run the `setup-daps-and-new-connectors` playbook for the participant-ids you need to create. _Note: If you need to be able to query the Logging House Server as an admin, you must run this for the participant-id you defined as admin in the previous step._
5. `docker compose down` and `docker compose up -d` once again, so that the Logging House Server can start up properly. *Note: It will still produce the same errors until Keycloak has started, but these should disappear aftewards.* 
5. Using the files that will be crated for the admin participant, and the participant-deployment repository, deploy your connectors and related components. See the documentation in that repository for further information.
