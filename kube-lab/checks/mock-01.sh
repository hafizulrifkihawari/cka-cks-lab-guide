expect_eq "M1 pod m01-web is Running" "Running" jp mock pod/m01-web '{.status.phase}'
