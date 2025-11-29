# 🌐 Lab 4 – Static Website Hosting on Amazon S3 (Terraform)

This lab demonstrates how to create and host a static website on Amazon S3 using Terraform.
You will learn how to create an S3 bucket, enable versioning, upload website files, configure static hosting, and apply a bucket policy that allows public read access.

---

## 🎯 What I Built

By the end of this lab, my infrastructure includes:

* A uniquely named S3 bucket (random_pet + timestamp)
* Versioning enabled
* Bucket ownership enforced (no ACLs)
* Public access allowed via bucket policy
* Static website hosting enabled (index.html + error.html)
* Website assets uploaded via Terraform
* Correct MIME types for HTML, CSS, JPG (preventing blank-page issue)

---

## 🏗 Architecture Overview

```bash
+-----------------------------------------------------------+
|                    Amazon S3 Bucket                       |
|   (clean-dogfish-20251129-063440)                         |
|                                                           |
|   - index.html        --> text/html                       |
|   - styles.css        --> text/css                        |
|   - cat.jpg           --> image/jpeg                      |
|   - error.html        --> text/html                       |
|                                                           |
|   Versioning: Enabled                                     |
|   Public Access: Allowed via Bucket Policy                |
|   ACL: Disabled (BucketOwnerEnforced)                     |
|                                                           |
|   Static Website Endpoint:                                |
|   http://<bucket>.s3-website-us-east-1.amazonaws.com      |
+-----------------------------------------------------------+
```
---

## 🧩 Key Terraform Concepts Used

✔ **random_pet**
Generates fun bucket names like ***clean-dogfish-20251129-063440***.

✔ **formatdate + timestamp**
Used to make bucket names globally unique.

✔ **aws_s3_bucket**
Creates the S3 bucket.

✔ **Ownership Controls**
```bash
object_ownership = "BucketOwnerEnforced"
```
Disables ACLs and makes bucket policies the only source of access control.

✔ **Public Access Block**
All restrictions disabled to allow public site hosting.

✔ **Versioning**
Useful for tracking object changes.

✔ **Bucket Policy**
Allows anonymous users (Principal: "*") to read objects.

✔ **Website Hosting**
Defines index.html and error.html.

✔ **aws_s3_object with correct MIME types**
Critical step. Prevented blank website issue.

---

## ⚠️ Important Lesson Learned

**S3 static hosting requires correct MIME types**.

Terraform uploads files as:

```bash
Content-Type: application/octet-stream
```

Which caused my HTML to load as **blank page**.

Fix was adding:
```bash
content_type = "text/html"
```

…and mapping types per file.

This was the REAL bug that separated **console success** from **Terraform failure**.

---

## 📂 Repository Structure

```bash
Lab4/
│
├── main.tf
├── s3.tf
├── variables.tf
├── outputs.tf
│
└── website/
    ├── index.html
    ├── error.html
    ├── styles.css
    └── cat.jpg
```
---

## 📝 What I Learned in Lab 4

* How to create and configure S3 via Terraform
* The difference between ACL vs Bucket Policy
* How Public Access Block affects static hosting
* Why **BucketOwnerEnforced** is the recommended setting
* How random_pet + timestamp ensures unique bucket names
* How to use **aws_iam_policy_document** correctly
* Why MIME type mapping is critical for static websites
* How to debug S3 hosting issues like a DevOps engineer
* How console hides problems Terraform requires you to solve manually

---

⭐ **Made with passion and coffee by [Dmytro Korobko](https://github.com/dmytrokorobko)**
