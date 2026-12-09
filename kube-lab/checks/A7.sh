# Lab A7: DaemonSet update strategies, namespace lab
expect_eq "ds-one uses RollingUpdate" "RollingUpdate" jp lab ds/ds-one '{.spec.updateStrategy.type}'
expect_eq "ds-one template uses nginx:1.26" "nginx:1.26" jp lab ds/ds-one '{.spec.template.spec.containers[0].image}'
WANT=$(jp lab ds/ds-one '{.status.desiredNumberScheduled}')
expect_eq "every ds-one pod is updated" "$WANT" jp lab ds/ds-one '{.status.updatedNumberScheduled}'
