## The office and the workshop

In **Buildings Written in a File** you read the papers of a Kubernetes. Today there is a real one that answers. Or rather, half of one:

```
 you ── kubectl ──►  API server  ──►  etcd            THE OFFICE: it says yes or no, and writes it down.
                         │            (its memory)    It is here, and it is the real program
                         ▼
                       nodes  ──► the pods run        THE WORKSHOP: it is not here
```

Without a workshop, no pod starts. All of them say `Pending`, *waiting for a place*. But almost all the security of a cluster is decided in the office: who may ask, what they may ask for, and which pods get in.

Press **Start machine**.

```run
cat NOTES.txt
kubectl get namespaces
kubectl get pods -A
```

`kubectl` is the only command that you need. It always has the same shape:

```
kubectl  get      pods      -n payments
         └ what   └ which   └ in which room (namespace). -A is all of them
           to do    things
```

The office does not know if you are a person, a program or a thief. It sees a **key**, and it asks two things: *who are you?* and *may you?*

## Ask as if you were another

You do not have to guess what an account may do. The office answers, and with `--as` an administrator can ask as if they were somebody else:

```run
kubectl auth can-i list pods -n payments --as=leo
kubectl auth can-i get secrets -n payments --as=leo
```

The programs have accounts too, the **ServiceAccounts**, and their full name is long: `system:serviceaccount:ROOM:NAME`.

```run
kubectl auth can-i list pods -n payments --as=system:serviceaccount:tools:backup
```

In `NOTES.txt` Ada says that three programs only need to see the pods of `payments`. Two are in `tools` and one is in `shop`. Ask for each one of them if it can `get secrets`.

[[who]]

Where does it come from? In the bindings, with `-o wide`, you see who receives each role. And `describe` says what a role gives:

```run
kubectl get rolebindings -n payments -o wide
kubectl describe role viewer -n payments
kubectl describe role see-pods -n payments
```

`viewer` sounds harmless. But it says `*.*`, *everything*, and in *everything* there are the secrets. Kubernetes brings a role of its own that is called `view`, and it leaves the secrets out on purpose. (In this machine `view` is empty. The program that fills it is another part of a cluster, and it is not here.)

> `list` is as strong as `get`. Whoever can list the secrets receives them with their values inside.

## Who is the boss?

`payments` is one room. A **ClusterRoleBinding** is for the whole building, and `cluster-admin` can do everything:

```run
kubectl get clusterrolebindings -o wide | grep cluster-admin | tr -s ' '
```

(`tr -s ' '` turns many spaces into one, because this table is very wide.) In each line you have the name of the binding, its role, its age, and who has it.

The group `system:masters` comes with the cluster. It is the master key, and it is kept in a safe.

[[old]]

A binding cannot be corrected: you delete it and make another one. These are the commands, with their gaps:

```
kubectl delete clusterrolebinding NAME
kubectl delete rolebinding NAME -n payments
kubectl create rolebinding NAME -n payments --role=ROLE --serviceaccount=ROOM:ACCOUNT
```

[[boss]]

## One permission that brings others

Leo cannot read the secrets of `payments`. You have asked, and the office has said no. Look at everything that he may do there:

```run
kubectl auth can-i --list -n payments --as=leo
```

(The lines with `selfsubject…` and with addresses are the ones that everybody has: they are to ask *who am I?* and *what may I do?*)

Now think of a pod. In its file it can say *give me this secret*, and *I use this account*. The office does not ask if the person who writes the pod could read that secret. It asks if they may make the pod.

[[more]]

It is not a flaw. It is how it works, and it is why a room is the real wall: put in the same namespace only what may be together.

## Which pods get in?

A role says **who** may create pods. It does not say what kind of pods. For that, each room can have a guard at the door, **Pod Security**, and you switch it on with a label:

| Level | It accepts |
|---|---|
| `privileged` | anything. It is what you have if you say nothing |
| `baseline` | it refuses the worst: `privileged: true`, the disk or the network of the machine |
| `restricted` | only pods that have given away everything that they do not need |

```
kubectl label namespace shop pod-security.kubernetes.io/enforce=restricted
```

Put it on `shop`, and read the answer. The website that is there already does not obey, and the guard only warns you: it looks at who comes **in**, and not at who is inside.

So the website has to go out and come in again. Its file is `web.yaml`:

```
kubectl delete pod web -n shop
kubectl apply -f web.yaml
```

The guard says no, and it says everything that is missing, in one long line. Correct the file with `nano web.yaml`. You know most of it. There is one new thing, `seccompProfile`, a list of what a program may ask the Linux below it for:

```yaml
        seccompProfile:
          type: RuntimeDefault
```

It goes inside `securityContext`, like the others.

And one more line that the guard does not ask for. Each pod receives, in a file, the key of its account. A website never speaks to the office, so if somebody gets into it, that key is a present. Below `spec:`, at the height of `serviceAccountName`:

```yaml
  automountServiceAccountToken: false
```

[[floor]]

## One door between two rooms

You read it in the other room: if nobody says the opposite, **all the pods can talk with all the others**. A **NetworkPolicy** closes it. The first one is always the same, *nobody comes in*:

```run
cat wall.yaml
```

`podSelector: {}` is *all the pods of this room*, and there is no list of who may come in. Then you open one door. This one is from another company, so that you see the shape:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: kitchen-to-stock
  namespace: stock
spec:
  podSelector:                          # whose door is it?
    matchLabels:
      app: shelves
  policyTypes: ["Ingress"]
  ingress:
    - from:                             # who comes in?
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: kitchen
          podSelector:
            matchLabels:
              app: cook
      ports:
        - port: 9000
```

Look at the dashes below `from`. In YAML, a dash begins a new element of a list, and each element is a permission by itself:

| | It says |
|---|---|
| `- namespaceSelector` and, below it, `podSelector` without a dash | from the room `kitchen` **and** with the label `cook` |
| `- namespaceSelector` and `- podSelector`, two dashes | anybody from `kitchen`, **or** any `cook` of this room |

One dash too many, and the door is open for a whole room. Nobody receives an error.

Write yours at the end of `wall.yaml`, for the door that Ada describes in `NOTES.txt`. Two things in the same file go with a line `---` between them. Then:

```
kubectl apply -f wall.yaml
```

[[wall]]

> The office keeps the policy, but who obeys it is the program of the network in each node, and some of them do not. In a real cluster, after closing a door, try to get in through it.

## What did they do this morning?

The office writes down each call: it is the **audit log**. It has to be switched on, and in many clusters nobody has done it. Ada has. `calls` is a small program of ours that puts it in columns:

```run
calls
```

The second column is the answer: `200` is yes, `403` is *you may not*. A `403` alone is somebody who made a mistake, or somebody who is trying doors. Look at what the same account did **after** it.

You know which program could read the secrets. Did somebody use it?

[[taken]]

How did they know the name? They read the pod `api` first: its file says which secret it uses.

## Tell Ada

[[note]]

## What you can do now

You can ask a cluster what each account may do, take away what is too much without stopping a program, put a guard at the door of a room, open one door in a wall, and read who asked for what.

If you want to see pods that really run, **kind** and **minikube** make a small whole cluster on your computer, free. All that you typed today works there.

Write your five lines in the notebook. Next comes **The Company Directory**.
