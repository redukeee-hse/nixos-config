# Local package catalogue. Add new recipes here.
{ pkgs }:
{
  chatgpt = pkgs.callPackage ./chatgpt { };
  happ = pkgs.callPackage ./happ { forceXwayland = true; };
  jaeger = pkgs.callPackage ./jaeger { };
  go-tools = pkgs.callPackage ./go-tools { };
  postman = pkgs.callPackage ./postman { };
}
