# Releasing a version

A tag in git publishes a version: GitHub runs the checks, builds the three installers with the number of the tag, and puts them in [the releases](https://github.com/lucaspbertoncello/terminasks/releases). The number is not written in any file. These are the four commands, in the folder of the project, for version `0.1.0`:

1. See which e-mail goes in the tag, where anyone can read it:

   ```
   git config user.email
   ```

   It prints one address. If it does not end in `@users.noreply.github.com`, stop: that is a personal address. The one to use is in `Settings`, `Emails`, on GitHub, and `git config user.email "<that address>"` changes it.

2. Bring what is in `main` on GitHub. It changes no file in the folder:

   ```
   git fetch origin main
   ```

   It prints a line that ends in `main -> FETCH_HEAD`.

3. Create the tag on the last commit of that `main`, whatever branch the folder is in:

   ```
   git tag -a v0.1.0 -m "What changed, in a few words" origin/main
   ```

   It prints nothing. The message is the title of the version, the one that the app shows when it tells that there is a new one: write it in Portuguese. To say more in the page of the version, add another `-m "..."` before `origin/main`.

4. Send the tag. This is what publishes:

   ```
   git push origin v0.1.0
   ```

   It prints a line with `[new tag] v0.1.0 -> v0.1.0`. In the `Actions` tab of GitHub, a run with the name of the tag starts. When all of it is green, the version is in the releases, with its three files.

A tag is `v` and three numbers, as `v0.1.0`: the checks refuse any other. The next one is always greater.

## If the checks refuse it

First see whether the version is in [the releases](https://github.com/lucaspbertoncello/terminasks/releases).

- **It is not there, and something has to be fixed.** Delete the tag on GitHub and in the folder, fix it in `main`, and start again from the second command, with the same number:

  ```
  git push origin --delete v0.1.0
  git tag -d v0.1.0
  ```

  The first prints a line with `[deleted] v0.1.0`; the second, `Deleted tag 'v0.1.0'` and the start of its number. Do not leave a tag with no version: the checks take it for a published one, and compare the format of the database with it.
- **It is not there, and it was only the machine of GitHub,** as a download that failed. In the page of the run, click `Re-run failed jobs`.
- **It is there.** Someone may already have it: that number is never used again. Fix it in `main` and release the next one, `v0.1.1`.
