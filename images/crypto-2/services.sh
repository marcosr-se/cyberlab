#!/bin/bash
exec runuser -u student -- env HOME=/home/student panel-tls start
