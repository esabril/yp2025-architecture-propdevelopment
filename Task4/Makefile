# make check-users DEFAULT_CONTEXT=docker-desktop
check-users:
	kubectl config use-context $(DEFAULT_CONTEXT)
	$(MAKE) set-roles
	$(MAKE) create-user USER=anna GROUP=developers
	$(MAKE) create-user USER=amir GROUP=devops
	kubectl config use-context anna-context && kubectl get secrets || true
	kubectl config use-context amir-context && kubectl get secrets
	kubectl config use-context $(DEFAULT_CONTEXT)

set-roles:
	kubectl apply -f role.yaml
	kubectl apply -f rolebinding.yaml

# create-user USER=alice GROUP=developer
create-user:
	$(CURDIR)/create_user.sh $(USER) $(GROUP)

delete-user:
	kubectl delete CertificateSigningRequest $(USER)
	kubectl config delete-context "$(USER)-context"
	kubectl config delete-user $(USER)