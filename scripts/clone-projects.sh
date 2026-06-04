#!/usr/bin/env bash

gh repo clone zakkak/mandrel
gh repo clone zakkak/mx
gh repo clone zakkak/mandrel-packaging
gh repo clone zakkak/quarkus

cd mandrel
git remote add backports-25-zakkak git@github.com:zakkak/graalvm-community-jdk25u
git remote add backports-21-zakkak git@github.com:zakkak/graalvm-community-jdk21u
git remote add backports-25 git@github.com:graalvm/graalvm-community-jdk25u
git remote add backports-21 git@github.com:graalvm/graalvm-community-jdk21u
git worktree add ../backports-25 backports-25/master
git worktree add ../backports-21 backports-21/master
