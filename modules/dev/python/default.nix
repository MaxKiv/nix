{
  config,
  pkgs,
  username,
  ...
}: {
  environment.systemPackages = with pkgs; [
    poetry # useful to generate poetry.lock files
    pylint
    basedpyright
    ruff
    python312Packages.debugpy
    uv

    (python3.withPackages (ps: [
      ps.numpy
      ps.pandas
      ps.requests
      ps.flask
      ps.bottle
      ps.scikit-learn
      ps.matplotlib
      ps.pillow
      ps.pytest
      ps.setuptools
      ps.pip
      ps.virtualenv
      ps.httpx
      ps.aiohttp
      ps.sqlalchemy
      ps.psycopg2
    ]))
  ];
}
