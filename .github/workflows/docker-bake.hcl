group "default" {
  targets = ["test", "app", "packages"]
}

target "test" {
  context    = "."
  dockerfile = "Dockerfile"
  target     = "test"
  tags       = ["pipeline-demo:test"]
}

# One test image per architecture, so CI can run each on a runner of its own architecture.
target "test-amd64" {
  inherits   = ["test"]
  tags       = ["pipeline-demo:test-amd64"]
  platforms  = ["linux/amd64"]
  output     = ["type=docker,dest=out/test-amd64.tar"]
}

target "test-arm64" {
  inherits   = ["test"]
  tags       = ["pipeline-demo:test-arm64"]
  platforms  = ["linux/arm64"]
  output     = ["type=docker,dest=out/test-arm64.tar"]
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
