# Background Jobs Study Path (You Do the Work)

A step-by-step, hands-on guide. Each step has **tasks** for you to do. Go at your own pace; check off items as you complete them.

---

## Step 1: Understand background jobs and the Active Job framework

**Goal:** Know *why* we use background jobs and how Rails’ Active Job fits in.

### Tasks

- [ ] **Read** the Rails Guides: [Active Job Basics](https://guides.rubyonrails.org/active_job_basics.html). Focus on:
  - “Introduction” and “Why use Active Job?”
  - “Creating a job” (generator, `perform` method)
  - “Enqueuing the job” (`perform_later`, arguments)
  - “Job vs. model/controller”: jobs run *outside* the request; the request returns before the job runs.

- [ ] **In your head (or on paper):** For this app, when a user uploads an image, what happens in the request, and what happens later in a job? Trace from the controller to `ImageProcessJob`.

- [ ] **In the app:** Find where `ImageProcessJob` is enqueued (search for `ImageProcessJob.perform_later` or similar). See what arguments are passed and when it’s called.

- [ ] **Checkpoint:** You can explain: “A background job is … Active Job is … and in this app the job is enqueued when ….”

---

## Step 2: Install and configure Solid Queue

**Goal:** Know how Solid Queue is set up in this project and whether it’s the default in Rails 8.

### Tasks

- [ ] **Check Rails version:** Run `bin/rails -v` in this project. If it’s Rails 8, check the [Rails 8 release notes](https://guides.rubyonrails.org/8_0_release_notes.html) (or `rails new --help`) to see if Solid Queue is the default queue adapter.

- [ ] **Find the adapter config:** Search the codebase for `solid_queue` or `config.active_job.queue_adapter`. Note where it’s set (e.g. `config/application.rb` or environment config).

- [ ] **Open** `config/initializers/solid_queue.rb`. In your own words, what runs when a Solid Queue worker starts? (You don’t have to change it; just understand it.)

- [ ] **Open** `config/queue.yml`. This is Solid Queue’s config. Note:
  - Which queues are used (`*` means all).
  - What `threads` and `processes` mean for workers.
  - The difference between `development` and `production` if any.

- [ ] **Checkpoint:** You can explain where the queue adapter is set and what `config/queue.yml` controls.

---

## Step 3: Create and run simple jobs with priorities and scheduling

**Goal:** Enqueue jobs yourself, use queues/priorities, and see them run.

### Tasks

- [ ] **Create a job by hand (no generator):**
  - Add a new file `app/jobs/hello_job.rb`.
  - Define a job that inherits from `ApplicationJob`, uses `queue_as :default`, and in `perform(name)` logs something like “Hello, \<name\>” (use `Rails.logger.info`).
  - Enqueue it from the Rails console: `HelloJob.perform_later("YourName")`. Watch the console or log file; confirm the job ran and you see your message.

- [ ] **Use a different queue and priority:**
  - In `HelloJob`, change to `queue_as :low` (or another name).
  - In `config/queue.yml`, ensure that queue is processed (e.g. `queues: "*"` already covers all). Enqueue again and confirm it still runs.
  - Try enqueueing with a priority: `HelloJob.set(priority: 10).perform_later("Test")`. (Higher number = higher priority in Solid Queue.) Change the number and enqueue a few jobs; see whether order of execution changes.

- [ ] **Schedule a one-off in the future:**
  - In the console: `HelloJob.set(wait: 1.minute).perform_later("Future")`. Check the logs after about a minute to see it run.
  - Try `HelloJob.set(wait_until: 1.hour.from_now).perform_later("Later")` and understand the difference between `wait` and `wait_until`.

- [ ] **Study your existing job:** Open `app/jobs/image_process_job.rb`. Find:
  - The queue name (`queue_as`).
  - The concurrency limit (`limits_concurrency`). In your own words, what does it do?
  - Where retries and discard are configured (`retry_on`, `discard_on`). Don’t change them yet; just note them for Step 5.

- [ ] **Checkpoint:** You have enqueued a job from the console, used a queue/priority, and scheduled a delayed job. You can point to the priority and scheduling options in `ImageProcessJob`’s config.

---

## Step 4: Production setup — concurrency, performance, reliability

**Goal:** Understand how this app is tuned for production and what you’d change under load.

### Tasks

- [ ] **Concurrency:** In `config/queue.yml`:
  - Find `processes` and `threads`. What’s the total number of job “slots” in development? (e.g. processes × threads.)
  - Find where `ENV["JOB_CONCURRENCY"]` is used. How would you run more worker processes in production?

- [ ] **Reliability:** In `app/jobs/application_job.rb`:
  - What does `rescue_from(Exception)` do with errors? (Where do they go?)
  - Read the commented `retry_on` / `discard_on` lines. When might you turn those on?

- [ ] **In `ImageProcessJob`:**
  - What happens if the image record or file is missing? (Which callback?)
  - What happens for other errors (e.g. ImageMagick failure)? How many retries and with what delay?

- [ ] **Experiment (optional):** Temporarily break the job (e.g. raise an error in `perform`) and enqueue it. Watch logs for retries, then (if applicable) for discard or failure. Revert the change when done.

- [ ] **Checkpoint:** You can explain how worker concurrency is configured and how this app handles job errors and retries.

---

## Step 5: Advanced features — recurring jobs, retries, monitoring

**Goal:** Use recurring jobs, tune retries, and know how to observe jobs.

### Tasks

- [ ] **Recurring jobs:**
  - Open `config/recurring.yml`. See the `recurring_demo` entry under `development`: which job runs and how often?
  - Open `app/jobs/recurring_demo_job.rb`. Run the app with Solid Queue (`bin/jobs` or whatever command you use). Wait at least one minute and check the log for `[RecurringDemoJob]` messages.
  - Add a new recurring job: create `app/jobs/hourly_reminder_job.rb` that logs “Hourly reminder.” In `config/recurring.yml` under `development`, add an entry that runs this job every hour. Restart the job worker and confirm in the logs (you can use a short schedule like “every 2 minutes” first to test).

- [ ] **Retries:**
  - In the Rails Guides or Solid Queue docs, look up “retry” and “backoff.” In `ImageProcessJob`, what’s the retry policy? Try changing `attempts` or `wait` (e.g. to `wait: 10.seconds, attempts: 5`), enqueue a job that fails, and watch the logs to see retries and delays. Revert when done.

- [ ] **Monitoring:**
  - Find how to list or inspect jobs in Solid Queue (e.g. `SolidQueue::Job` in the console, or the Solid Queue README). In the console, run a query to see recent or failed jobs.
  - If you use an error service (e.g. Sentry), see how `ApplicationJob`’s `rescue_from` sends errors there. You don’t have to set up Sentry; just trace the code path.

- [ ] **Checkpoint:** You have added a recurring job, observed retries, and inspected jobs in the console (or docs).

---

## Step 6: Integration with infrastructure and scaling

**Goal:** See how jobs fit into the rest of the stack and how to scale.

### Tasks

- [ ] **Process model:** In your own words: when you run the Rails server, does it run job workers? When you run the job worker process (e.g. `bin/jobs`), what is it doing? Draw or describe: “Web requests → app; Job worker → reads queue, runs jobs.”

- [ ] **Scaling workers:** List three ways you could run more job workers in production (e.g. more processes on one machine, more machines, or different queue config). Don’t implement; just list.

- [ ] **Database:** Solid Queue uses the app’s database for the queue. What tables might it use? (Check `db/schema.rb` or migrations for `solid_queue`.) Why might you later consider a dedicated queue backend (e.g. Redis) for very high throughput?

- [ ] **Deployment:** Read one “deploy Rails with Solid Queue” or “Background jobs on Heroku/Render/Fly” guide. Note: how do they start the worker process? What env vars or config do they use?

- [ ] **Checkpoint:** You can describe how web and job processes relate and how you’d scale and deploy workers.

---

## Optional: Fix a real bug

In `app/jobs/image_process_job.rb` there is a line that’s meant to “simulate a long-running job” but is in the wrong place (so it doesn’t run inside `perform`). Find it and move it to the right place so the simulation actually runs when the job runs. Run the job and confirm in the logs or by timing that the delay happens.

---

## Progress checklist

- [ ] Step 1: Background jobs & Active Job
- [ ] Step 2: Solid Queue install & config
- [ ] Step 3: Create jobs, priorities, scheduling
- [ ] Step 4: Production concurrency & reliability
- [ ] Step 5: Recurring jobs, retries, monitoring
- [ ] Step 6: Infrastructure & scaling
- [ ] Optional: Bug fix in `ImageProcessJob`

Done with a step? Mark it and move on. Take your time; the goal is to understand and do the work yourself.
