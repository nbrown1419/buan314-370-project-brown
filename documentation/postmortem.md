# Postmortem: the assistant as a partner

Rating: strong partner, useful with supervision, or left more to be desired.

| Task | Rating | Evidence | What I had to supply or catch |
|---|---|---|---|
| Brainstorming research questions | N/A | N/A | Went through multiple prompts to settle on one outside of Claude Code, so no records of the official prompts were used. |
| Refining the problem statements | Strong Partner | In row 5 (Dec 2), I pasted three problem statements and asked for them to be added to proposal.md. Claude added them word for word, labelled Descriptive, Predictive and Prescriptive, then committed and pushed. On Dec 8 I refined the predictive statement on GitHub (commit c626fe5), with no prompt. | I wrote the statements and asked them to be refined |
| Searching for data | N/A | N/A | I already had the Minneapolis file chosen outside of Claude Code. |
| Checking data viability | Strong Partner | In row 18 (Dec 3), I asked for each criterion to be scored pass, concern or fail, with evidence, plus a go / rescope / no-go recommendation. It came back with 9 pass, 1 concern (room to grow) and 1 fail (privacy: InspectorComments holds emails, phone numbers and staff names). It recommended "go" and left the decision to me. Before this, in row 17, I went back and reset an earlier filled-in scorecard so it could be redone. Later, in row 88 (Dec 13), the correlation row was rewritten with processed-data numbers in place of raw-file numbers.  | I made the go decision, chose to throw away the first scorecard (row 17), and approved replacing the raw-file correlations (row 88). |
| Collecting data and recording provenance | Strong Partner | In row 7 (Dec 2, which was the second attempt after going back in the conversation), I asked for a script that downloads the data and dictionary and records addresses, date, size, checksum, rows and columns. It came back with 01_download_data.R, reading 50,122 rows × 38 columns, which matches the publisher's count. It kept the raw CSV out of Git because of InspectorComments. In row 11, I limited the follow-up to "Only steps 1 and 2". The data citation and "what one row is" were left unverified. | I redid the first attempt and limited the scope in row 11. Two provenance items are still unverified (publisher did not state it, was told to proceed). |
| Cleaning and preprocessing | Strong Partner | In row 21 (Dec 6), I asked for a cleaning script that applies only my approved steps and reports rows before and after each one. The script stopped at step 16 because it found 4,663 inspections where the plan predicted 4,664 (step 13 had dropped one). It also found the plan's step 19B count should be 2, not 3, and it wrote nothing. I approved the corrected counts in row 22, and the result was 4,663 rows × 21 columns. | I decided all 21 cleaning-plan steps and approved the corrected counts. The miscounts were in the plan Claude had written, and Claude's own built-in checks caught them. In row 26 I chose to fix the list of allowed neighborhood values at the 84 names found in the data. |
| Building the codebook | Strong Partner | In row 24 (Dec 6), I asked for a codebook with one row per variable. This was the second attempt as I went back after row 23. It came back as a script that builds the codebook: 8 variables quoted from the city's dictionary, 13 marked UNDOCUMENTED, labels left blank. 11 labels were still blank twelve days later. The row 124 audit found "(no label yet)" on the page's Figure 13, and I approved typed labels in row 125. | I rejected the first attempt, but the blank labels were filled in at a later date. |
| Exploratory analysis | Strong Partner | In row 33 (Dec 6), I asked for alternative explanations of my problem statement, without having my sentence rewritten. It came back with three: restaurants serving workers and visitors rather than residents (the data has no population variable), many facilities at a few large venues, and more inspections per restaurant. It named one check for each and pointed out which of my words claimed more than the table shows. No check was run, as I had specified. | I specified the interpretation and the limits on what Claude could do. In row 41 Claude caught its own mistake, which was a first run had copied text into 5 blank labels. |
| Prototyping the visualizations | Strong Partner | In rows 65 to 66 (Dec 7), after a review listed five problems with Figure 6, I said "Fix all five". I went back on that version (a dot plot, 10 inches tall, with an added orange tint) and asked again: "Fix all five and make it into a scatter plot if possible". It came back as a scatter plot of each neighborhood's Priority 1 share against its number of inspections, with the count behind each share in the labels (ex. 8 of 8). All ten figure reviews listed five problems each, and 7 prompts were redone after going back. | I decided which problems to fix, threw out versions I didn't like, and asked for the change of chart form. |
| The interactive HTML report | Strong Partner | In row 124 (Dec 18), I asked for an audit of docs/index.html against the static report and output/tables, report only. It came back with 486 number spots checked, one mismatch shown as 11.49 when it should round to 11.50, "(no label yet)" on Figure 13, and nothing loaded from outside the page. I asked Claude to "Fix both" in row 125. Rounding was fixed where the numbers are produced, in the model scripts, and Claude found a second rounding error (Ward 13) along the way. | I asked for the audit and required report-only, then approved the fixes and the new labels. Earlier, in row 114, an invalid CSS color name had to be fixed found by Claude. |
| Regression models | Strong Partner | In row 95 (Dec 13), I wrote a 12-sentence interpretation of both models and asked for it to be checked, not rewritten. It came back with several sentences missing "holding the other predictors fixed", plus one sentence that drew a conclusion about future inspections from fitting-data error. It found no unit errors and no causal wording. In row 96, I had the revisions written to scratch/ so I'd have a record of them. | I chose the predictors. Claude asked me to choose rather than choosing itself (row 89). I chose ward over neighborhood, kept "(no ward)" as its own group (row 91), and wrote the interpretation. |
| Version control and GitHub | Strong Partner | In row 97 (Dec 13), at the end of the day, I asked for every changed file, a check that the logs were up to date, and a look at the commit message before committing. It came back having fixed three gaps: model_plan.md still said nothing was fitted, the comparison ward wasn't recorded, and the codebook didn't say how the models code the predictors. It committed and pushed. In row 109 (Dec 17), files deleted on disk by going back in a conversation were restored from Git. | The end-of-day check routine and the message preview were my prompts. Those checks found gaps four times (rows 14, 42, 97). |
| The replication package | Strong Partner | In row 101 (Dec 14), I asked for a fresh copy from GitHub, run using only the README, with every problem listed before anything was fixed. In that run, step 1 downloaded the city's current file, not the Dec 2 one, step 3 stopped (39,875 comments vs. 41,432 expected), and steps 4–15 never ran. It also said the package-restore step wasn't really tested, because this Mac already had the packages. I pushed for "Yes, Option 1" (row 103), a shareable copy of the data without InspectorComments. A fresh GitHub copy then ran all 15 steps in 23.9 s and matched. | I demanded the fresh-copy test and the list-before-fixing rule, and I chose Option 1. The package-restore caveat is still untested. |
| The static report in LaTeX | Strong Partner | In row 111 (Dec 18), Overleaf failed with "Float too large for page by 58.13332pt", and I asked for the cause, with only what the error required changed. It came back with the cause: Figure 2 was 9.5 inches tall against 9 inches of text height. It limited that figure's height on line 25 of 04_exploratory_analysis.tex and rebuilt the zip. | I compiled in Overleaf and brought back the error, since Claude can't run Overleaf. I also rebuilt the report from a new draft (row 108). Five LaTeX commits have no prompt-log row. |
| Preparing the presentation | N/A | N/A | The presentation aspect of the project was no longer required by Dr. Levkoff as of Dec 9. |

## Questions

### 1. Where was the assistant the strongest partner, and what about that task made it so?



### 2. Where did it leave the most to be desired, and what did that cost you: time, a wrong turn, an error that nearly reached a report?



### 3. Describe one mistake by the assistant that you caught, and how you caught it. Then describe one you nearly missed.



### 4. Show one prompt from early in the project and one from late, for similar tasks. What changed in how you ask?



### 5. Which part of this project could you now do without an assistant? Which part could you not?



### 6. In three sentences, what would you tell a student starting this project next term?

