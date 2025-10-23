cmd=$(aws configure export-credentials --profile $1 --format env)
eval $cmd
aws ecr get-login-password --region eu-west-1 | docker login --username AWS --password-stdin 791259062566.dkr.ecr.eu-west-1.amazonaws.com
docker compose up --build -d
