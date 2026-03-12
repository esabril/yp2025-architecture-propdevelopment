run-services:
	kubectl run front-end-app --image=nginx --labels role=front-end --expose --port 80
	kubectl run back-end-api-app --image=nginx --labels role=back-end-api --expose --port 80
	kubectl run admin-back-end-api-app --image=nginx --labels role=admin-back-end-api --expose --port 80
	kubectl run admin-front-end-app --image=nginx --labels role=admin-front-end --expose --port 80

apply-policy:
	kubectl apply -f non-admin-api-allow.yaml

check-btf:
	 kubectl exec admin-front-end-app -- curl --max-time 2 http://back-end-api-app || true
	 kubectl exec admin-front-end-app -- curl --max-time 2 http://admin-back-end-api-app

