{
  # The flake root as a plain path. Unlike `self`, it is safe to use in
  # arguments to aspects, which are read before the flake's outputs exist.
  _module.args.root = ../.;
}
