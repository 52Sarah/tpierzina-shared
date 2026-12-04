# Integration Testing with TestContainers, et. al.

Sometimes it is easier to connect to the pg database while a test is paused. Some tips:

The pg user/password used by the postgres image are: root/test.

The port changes with each run. Find it on the Containers page of Rancher Desktop, or:
```bash
docker container ls
```
