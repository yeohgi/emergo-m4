# WebEmergo

A two-player Emergo game built with Rails.

## Run locally

Use Ruby 3.3.5. From this folder, run:

```bash
gem install bundler -v 2.5.16
bundle install
bin/rails db:prepare
bin/rails server
```

Open `http://localhost:3000`. To try a game, sign in with two accounts using
separate browser profiles or one regular and one private window. Send a
challenge from one account and accept it with the other. White goes first.

## Course server

The group port is 36010. Once the app is set up on the server, start it with:

```bash
bin/rails server -b 0.0.0.0 -p 36010
```

The planned address is `http://cis3260.socs.uoguelph.ca:36010/`.
We haven't verified the server setup yet.
