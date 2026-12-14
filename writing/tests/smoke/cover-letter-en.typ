#import "../../lib.typ": *

#show: letter.with(
  sender: [
    Ada Lovelace \
    Department of Computational Engineering \
    Institute of Technology \
    ada.lovelace\@inst.edu
  ],
  recipient: [
    Editor-in-Chief \
    _Journal of Computational Engineering_
  ],
  date: datetime(year: 2026, month: 12, day: 11),
  subject: [Manuscript Submission: Second-Order Conservative Implicit Discretization for Stiff Transport],
  salutation: [Dear Editor,],
  signature: [
    *Ada Lovelace* \
    Corresponding Author
  ],
  enclosures: [Manuscript PDF, Supplementary Data],
)

Please consider our manuscript titled _Second-Order Conservative Implicit
Discretization for Stiff Transport_ for publication as an original research
article in the _Journal of Computational Engineering_.

Stiff multi-scale transport problems routinely force explicit integrators to
operate orders of magnitude below the accuracy time step. In this work, we
formulate a locally conservative second-order scheme paired with an algebraic
multigrid preconditioner that maintains uniform convergence across four orders
of magnitude in stiffness and reduces time-to-solution by more than a factor of
two on three-dimensional benchmarks.

We confirm that this manuscript is original, has not been published previously,
and is not under consideration elsewhere. All authors have approved the final
version and declare no competing financial interests.

Thank you for your time and consideration.
