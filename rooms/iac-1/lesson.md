## Two clicks and nobody knows

*Who opened port 22 to the whole internet?* It was done on a page of the cloud, with two clicks, one afternoon in March. There is no trace of the reason, and nobody dares to close it.

So companies do not build with the mouse any more. They write what they want **in a file**, and a program builds it. It is called **infrastructure as code**, and it changes your job in three ways:

- The file is in `git`: who changed what, when, and why.
- Somebody can read it **before** it exists. A mistake is repaired with a line, and not with an incident.
- What is copied from one project to the next one is also copied with its mistakes.

In this room nothing is built, because that costs money. You do what is done most: read, find the flaw, and correct it before somebody presses the button.

Press **Start machine**:

```run
cd ~/building
ls
```

## Read a building

`main.tf` is written for **Terraform**, the most common one. It has the shape of a list of things that you want to have:

```
resource "aws_db_instance" "orders" {       what it is, and the name that WE give it
  engine              = "postgres"          how we want it
  publicly_accessible = true
}
```

- `resource` is a thing that will exist. Its complete name joins the two: `aws_db_instance.orders`.
- `variable` is a gap, which is filled in from outside. It is used like this: `var.office`.
- A thing can speak of another one: `aws_s3_bucket.orders.id`.
- `ingress` is a door that lets people in. `cidr_blocks` says from where: `0.0.0.0/0` is **everybody**, and `198.51.100.20/32` is one address only.

```run
less main.tf
```

Read it with one question, resource by resource: *who can get here?*

[[door]]

## The memory of Terraform

How does it know what it has already built? It writes it down in another file, the **state**. In it is everything that it knows about each thing, and that means everything:

```run
head -20 terraform.tfstate
```

[[state]]

So the state never goes into `git`. It lives in a place of its own, encrypted, where two people cannot write at the same time and very few can read. If you find one in a repository, the secrets inside have to be **changed**, and deleting the file is not enough. You know why from **Containers Are Not Walls**: deleted is not gone.

## Repair it on paper

Go back to `main.tf`. Each mistake has its own repair:

| What it says | What it should say |
|---|---|
| a bucket that lets itself be opened | the four switches of `public_access_block`, on `true` |
| port 22 for `0.0.0.0/0` | only from the office: `[var.office]` |
| a database with an address on the internet | `publicly_accessible = false` |
| a disk that anybody can read | `storage_encrypted = true` |
| `password = "…"` | the line goes away, and in its place `manage_master_user_password = true` |

The last one asks Amazon to make up the password and to keep it in its safe. Nobody writes it, nobody knows it, and it is not in the state either. (There is another way, a variable with `sensitive = true`. It hides the password on the screen, but it goes on being in the state.)

Use `nano main.tf`. To see if Terraform can read it, without building anything:

```run
tf-check main.tf
```

[[tf]]

## Before you press the button

Terraform has two commands. `terraform plan` tells you what it **would** do. `terraform apply` does it: it makes the machines, the disks and the networks of the file. That is called **resource provisioning**. Between one and the other is the most important minute of the day.

Leo has asked for the plan of your repair:

```run
cat plan.txt
```

`~` is a change on the spot. `+` is something new, and `-` something that goes. Now look for the strangest one, `-/+`.

[[plan]]

## Many boxes: Kubernetes

You know what a container is. **Kubernetes** looks after hundreds of them: you say *I want two of these, always*, and if one dies, it starts another one. Four words are enough to read its files:

```
  Deployment   "I want two shops"
      │
      ├──► Pod ── container        each pod is one or more containers that live together
      └──► Pod ── container
  Service      the door with a name, in front of the pods
  Namespace    a room with a name, to keep things apart
  Node         the real machine on which the pods run
```

They are written in YAML, which you know from the Sigma rules: the **spaces** at the beginning say what is inside what.

```run
cat shop.yaml
```

Everything that you learned about containers is here with another name. `privileged: true` takes the walls down. And `hostPath: /` puts the **whole disk of the machine** inside the shop.

If somebody comes in through a flaw of the shop, they do not have a shop. They have the machine, and with it all the other pods. This is what a good one says:

```yaml
          image: registry.lantern.example/shop:2.4.1
          securityContext:
            runAsNonRoot: true
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop: ["ALL"]
```

Correct yours with `nano shop.yaml`. The volume of the machine is not needed for selling lamps: the block `volumes` and the block `volumeMounts` go away.

```run
yaml-check shop.yaml
```

[[pod]]

## It is called Secret

Kubernetes has a thing for passwords, and its name makes people feel safe:

```run
cat secret.yaml
```

[[hidden]]

A `Secret` is not encrypted. It is written in base64, so that any character fits. What it gives you is another thing: it can have **other permissions** than the rest. So this file does not go to `git`, and in the cluster you switch on the encryption of the secrets, which does not come switched on by itself.

## Who gives the orders here?

Inside the cluster each program has an account, a **ServiceAccount**. What it may do is written in two pieces: a *role* (what can be done) and a *binding* (who has it). And there are two sizes:

| | It is good for |
|---|---|
| `RoleBinding` | one namespace |
| `ClusterRoleBinding` | the whole cluster |

There is a role that can do everything, everywhere, `cluster-admin`. It is right for two or three people. For a program, almost never.

```run
grep -n -A 7 cluster-admin roles.yaml
```

[[boss]]

And one more thing that surprises everybody. If nobody says the opposite, **all the pods can talk with all the others**, of any namespace. The thing that closes that is called `NetworkPolicy`, and it begins as a good firewall does: no to everything, and then what is needed.

## Let a machine read it first

You have found eight mistakes with your eyes. In a company there are four thousand lines, and they change every day. There are programs that read these files and look for what you have looked for: **Trivy**, **Checkov**, **KICS**. Checkov and KICS were born to read these files. Trivy was born to open the image of a container, and to compare the packages inside with the list of known flaws. Each year they learn a little of the work of the others. They are put in the pipeline, and a bad change does not go in.

They find the open port very well. They do not know that this database is the one of the orders, nor that `apply` is going to delete it. That is still your job.

[[note]]

## What you can do now

You can read a building before it exists: Terraform and Kubernetes, their doors, their secrets, and who gives the orders. You know that a right change can destroy a database, and where it is seen.

Write your five lines in the notebook. If you have a project of your own with a `Dockerfile`, a `compose.yaml` or some `.tf`, read it tomorrow with these eyes. You will need them in **Capstone Code: Real World**. And if you want a Kubernetes that answers, next comes **Who May Move the Boxes?**.
