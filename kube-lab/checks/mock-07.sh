expect_eq "M7 secret m07-menu has dish=laksa" "laksa" \
  sh -c "kubectl -n mock get secret m07-menu -o jsonpath='{.data.dish}' | base64 -d"
expect_eq "M7 the kitchen reads /menu/dish" "laksa" kubectl -n mock exec deploy/m07-kitchen -- cat /menu/dish
