{ pkgs, ... }:

let
  localPackages = import ../../../packages { inherit pkgs; };
  goTools = localPackages.go-tools;
in
{
  home.packages = with pkgs; [
    cmake
    gcc
    git
    gnumake
    go_1_27
    (dotnetCorePackages.combinePackages [ dotnet-sdk_8 dotnet-sdk_10 ])
    python312

    # Go service tooling, latest releases built with Go 1.27: linters/formatters
    # (v2 bundles gofumpt and goimports), OpenAPI codegen and SQL migrations.
    goTools.golangci-lint
    goTools.oapi-codegen
    goTools.goose

    # Protobuf / gRPC codegen (protoc + buf + Go plugins; go get -tool also works).
    protobuf
    buf
    protoc-gen-go
    protoc-gen-go-grpc

    localPackages.postman
  ];
}
