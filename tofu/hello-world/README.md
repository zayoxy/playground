# Terraform

Terraform is an open-source infrastructure as code (IaC) tool that allows you to define and provision infrastructure resources in a declarative manner.
This project is a simple hello world to discover how to use Terraform to provision a Docker container.

> [Terraform](https://developer.hashicorp.com/terraform) or the open-source alternative I've used that is COMPLETELY opensource, [OpenTofu](https://opentofu.org/).

## Progress

Just blindly applied the given command and code, must read the documentation thoroughly to really understand what is going on even if it kind of speaks for itself.

> Link to the [tutorial](https://developer.hashicorp.com/terraform/tutorials/docker-get-started)

## Cheatsheet

```bash
tofu plan # to see what changes will be made
tofu fmt # to format the code
tofu validate # to validate the code
tofu apply # to apply the changes (and create or update the infrastructure)
docker ps -a # See the applied changes in docker directly
tofu show # to see the current state of the infrastructure
tofu state list # to see the resources in the state file
tofu destroy # to destroy the infrastructure created in the terraform file.
```
