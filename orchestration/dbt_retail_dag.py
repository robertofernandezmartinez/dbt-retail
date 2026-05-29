from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator

default_args = {
    'owner': 'analytics',
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
}

with DAG(
    dag_id='dbt_retail_pipeline',
    default_args=default_args,
    description='Daily dbt pipeline for retail analytics',
    schedule_interval='0 2 * * *',  # Every day at 2am
    start_date=datetime(2024, 1, 1),
    catchup=False,
    tags=['dbt', 'retail', 'analytics'],
) as dag:

    dbt_run_staging = BashOperator(
        task_id='dbt_run_staging',
        bash_command='cd /opt/dbt_retail && dbt run --select staging',
    )

    dbt_run_marts = BashOperator(
        task_id='dbt_run_marts',
        bash_command='cd /opt/dbt_retail && dbt run --select marts',
    )

    dbt_test = BashOperator(
        task_id='dbt_test',
        bash_command='cd /opt/dbt_retail && dbt test',
    )

    dbt_docs = BashOperator(
        task_id='dbt_docs_generate',
        bash_command='cd /opt/dbt_retail && dbt docs generate',
    )

    # Pipeline order
    dbt_run_staging >> dbt_run_marts >> dbt_test >> dbt_docs
