extends "res://poses/blow_body.gd"
## O corpo da pose esta em blow_body.gd.
## POSE_ID fica neste arquivo, e nao no corpo, porque hibana_blow_grossa
## tambem declara POSE_ID e o GDScript nao deixa o filho redeclarar const.
const POSE_ID := ID
const POSE_NAME := DISPLAY_NAME
