---
name: empirical-research
description: Evaluate a new request, idea, or technical choice against project principles, goals and relevant skills using reproducible evidence.
---

# Empirical research

1. Frame the decision. Read the project's principles, goals, relevant skills and prior experiments. State which outcome should change, which constraints must hold and what finding would change your recommendation. Identify gaps without inventing project policy.
2. Compare the current behavior with the smallest credible alternative. Choose a primary measure and guardrail before collecting results. For a bug, define a reproducer and the expected behavior.
3. Run the cheapest discriminating check allowed by the project. Use a representative fixture, trace, benchmark or user observation. Hold inputs and environment constant across comparisons. Include an adverse case and repeat noisy measurements. Keep experiments reversible and protect private data.
4. Report what you actually observed for each option, with sample size, units, relevant revision and reproduction steps. Separate observations from interpretation. Look for an explanation that would contradict your preferred conclusion.
5. Recommend proceeding, changing direction, or gathering a specific missing observation. Tie the call to the goal and the principle that resolves the tradeoff. If a check was blocked, say what remains unverified and how to test it. Never report a proposed experiment as a result.

For an explicit implementation request, use the evidence to guide the work and verify the result. For research alone, stop at the recommendation.
