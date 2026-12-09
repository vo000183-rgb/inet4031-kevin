# Individual Reflection (Local VM only)

**Name:** Kevin Vo

## 1. What did you build?

I worked on improving the security of my incident tracking application on my local Ubuntu VM. I used different security tools to scan for vulnerabilities, tested access permissions, and made sure unauthorized pods could not access the database. I also created a control matrix, a risk register, three security policies, and a script that automatically collects security evidence. After completing these tasks, I rebuilt my environment on a new VM to make sure everything worked.

## 2. What surprised you?

What surprised me the most was how many issues I ran into while rebuilding my VM, even though everything worked on my original VM. I had issues with storage space, tool versions, and AppArmor, which prevented my database from starting. It took longer than I expected to figure out what was causing these issues. I also learned that not every finding from a security scan is an actual security issue, which is why it is important to review the results.

## 3. What would you do next?

If I had more time, I would work on fixing the remaining HIGH vulnerabilities and improving the security of my application. I would also do another rebuild using my updated README to make sure I did not miss any steps. I think automating more security checks would also help me catch issues earlier instead of finding them later.

## 4. Which success criteria did you not meet, and why?

I was able to meet most of the success criteria, with 14 out of 15 controls passing. The one control I did not pass was having zero fixable HIGH vulnerabilities. I was able to reduce the number of HIGH and CRITICAL findings from 61 to 54, but there were still seven fixable HIGH findings in my final scan. Instead of marking the control as passed, I documented the remaining findings and risks so they could be addressed in the future.
