group "default" {
  targets = ["test", "app", "packages"]
}

target "test" {
  context    = "."
  dockerfile = "Dockerfile"
  target     = "test"
  tags       = ["pipeline-demo:test"]
}

target "app" {
  context    = "."
  dockerfile = "Dockerfile"
  target     = "app"
  tags       = ["pipeline-demo:app"]
  platforms  = ["linux/amd64", "linux/arm64"]
}

target "restore" {
  context    = "."
  dockerfile = "Dockerfile"
  target     = "restore"
  output     = ["type=cacheonly"]
}

target "packages" {
  context    = "."
  dockerfile = "Dockerfile"
  target     = "packages"
  output     = ["type=local,dest=."]
}
