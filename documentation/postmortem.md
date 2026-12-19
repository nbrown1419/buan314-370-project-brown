# Postmortem: the assistant as a partner

Rating: strong partner, useful with supervision, or left more to be desired.

| Task | Rating | Evidence | What I had to supply or catch |
|---|---|---|---|
| Brainstorming research questions | N/A | N/A | Went through multiple prompts to settle on one outside of Claude Code, so no records of the official prompts were used. |
| Refining the problem statements | Strong Partner | In row 5 (Dec 2), I pasted three problem statements and asked for them to be added to proposal.md. Claude added them word for word, labelled Descriptive, Predictive and Prescriptive, then committed and pushed. On Dec 8 I refined the predictive statement yourself on GitHub (commit c626fe5), with no prompt. | I wrote the statements and asked them to be refined |
| Searching for data | N/A | N/A | I already had the Minneapolis file chosen outside of Claude Code. |
| Checking data viability | Strong Partner | In row 18 (Dec 3), I asked for each criterion to be scored pass, concern or fail, with evidence, plus a go / rescope / no-go recommendation. It came back with 9 pass, 1 concern (room to grow) and 1 fail (privacy: InspectorComments holds emails, phone numbers and staff names). It recommended "go" and left the decision to me. Before this, in row 17, I went back and reset an earlier filled-in scorecard so it could be redone. Later, in row 88 (Dec 13), the correlation row was rewritten with processed-data numbers in place of raw-file numbers.  | I made the go decision, chose to throw away the first scorecard (row 17), and approved replacing the raw-file correlations (row 88). |
| Collecting data and recording provenance | Strong Partner | In row 7 (Dec 2, which was the second attempt after going back in the conversation), I asked for a script that downloads the data and dictionary and records addresses, date, size, checksum, rows and columns. It came back with 01_download_data.R, reading 50,122 rows × 38 columns, which matches the publisher's count. It kept the raw CSV out of Git because of InspectorComments. In row 11, I limited the follow-up to "Only steps 1 and 2". The data citation and "what one row is" were left unverified. | I redid the first attempt and limited the scope in row 11. Two provenance items are still unverified. |
| Cleaning and preprocessing |  |  |  |
| Building the codebook |  |  |  |
| Exploratory analysis |  |  |  |
| Prototyping the visualizations |  |  |  |
| The interactive HTML report |  |  |  |
| Regression models |  |  |  |
| Version control and GitHub |  |  |  |
| The replication package |  |  |  |
| The static report in LaTeX |  |  |  |
| Preparing the presentation |  |  |  |
