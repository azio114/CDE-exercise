from airflow.sdk import DAG
from pendulum import datetime
from airflow.providers.standard.bash import BashOperator
from airflow.providers.standard.python import PythonOperator

with DAG(
    dag_id="my_first_dag",
    start_date=datetime(2026, 10, 31),
    schedule=None
):

    task_one = BashOperator(
        task_id="task_one",
        bash_command="echo 'I am balling'"
    )

    def message():
        print("This goes second")

    task_two = PythonOperator(
        task_id="task_two",
        pythoncallable=message
    )

    task_one >> task_two