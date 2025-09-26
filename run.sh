#!/bin/bash
export DB_DSN="host=/tmp port=5432 dbname=$USER user=$USER"
python3 grader.py
