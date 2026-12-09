# Lab A5: Jobs and CronJobs, namespace lab
expect_eq "job 'count' completed" "True" jp lab job/count '{.status.conditions[?(@.type=="Complete")].status}'
expect_eq "job 'batch' has 6 succeeded pods" "6" jp lab job/batch '{.status.succeeded}'
expect_eq "job 'batch' runs 2 at a time" "2" jp lab job/batch '{.spec.parallelism}'
expect_eq "cronjob 'nap' runs 14:30 on Monday" "30 14 * * 1" jp lab cronjob/nap '{.spec.schedule}'
