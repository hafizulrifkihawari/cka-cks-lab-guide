kubectl -n cron create cronjob nap --image=busybox --schedule='*/3 * * * *' -- sleep 30
kubectl -n cron get cronjob,jobs -w            # wait for the first Job (up to 3 minutes)
date -u                                         # e.g. 14:14 on Wednesday (3)
kubectl -n cron patch cronjob nap -p '{"spec":{"schedule":"24 14 * * 3"}}'
