expect_eq "M6 m06-nap runs Wednesday 07:15" "15 7 * * 3" jp mock cronjob/m06-nap '{.spec.schedule}'
expect_eq "M6 m06-nap uses busybox" "busybox" jp mock cronjob/m06-nap '{.spec.jobTemplate.spec.template.spec.containers[0].image}'
