#!/bin/bash
[ -e /run/lab/loaded ] && KUBECONFIG=/run/lab/admin.conf kubectl get --raw /readyz >/dev/null 2>&1
