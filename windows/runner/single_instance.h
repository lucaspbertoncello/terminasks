#ifndef RUNNER_SINGLE_INSTANCE_H_
#define RUNNER_SINGLE_INSTANCE_H_

// Claims the app for this process until the process ends. When another one
// already has it, brings the window of that one to the front and returns true:
// this process has nothing else to do. It also returns true when that window
// does not exist yet, because the other process is still opening it.
bool ShowRunningInstance();

#endif  // RUNNER_SINGLE_INSTANCE_H_
