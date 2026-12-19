import Law.Common

/-!
# Lei 139/2015 [anexo] (Estatuto da Ordem dos Contabilistas Certificados), arts. 118, 124-A (batch 022)

## Articles formalized
* 118 (projeto de pacto social of a company of certified accountants): approval by the conselho diretivo;
  tacit approval after 20 business days of silence (n.º 2), 40 business days when a professional partner,
  manager or executive director comes from another EU/EEA State and is not inscribed in the Order (n.º 3);
  the certificado de admissibilidade da firma must accompany the project (n.º 4).
* 124-A (permanent representations of EU/EEA professional organisations): equated to companies of certified
  accountants when the manager/administrator is a professional and the voting capital belongs mainly to the
  professionals and/or to organisations mainly owned and controlled by them (n.º 1); with no share capital, the
  voting-rights majority replaces the capital requirement (n.º 2).

## Modelling choices and readings
* Business days ("dias úteis") are counted by the caller and passed as `Nat` (business days elapsed since the
  project was submitted); holidays are outside the text. "não se pronuncie no prazo de 20 dias úteis" is read as:
  tacit approval once the elapsed count exceeds the deadline with no express pronouncement.
* 118 n.º 1: whether the project is compatible with the deontological principles and the Statute is a judgment of
  the conselho diretivo; it enters as the express decision (`Bool`), not decided here.
* 118 n.º 4: the text requires the certificate to be joined but does not say what its absence does to the tacit
  approval period. `projectComplete` encodes the requirement; `tacitlyApproved` follows n.º 2 literally and does
  not depend on it (`tacit_ignores_certificate`). This is a note, not a finding: the general rules on incomplete
  applications (not in this batch) may resolve it.
* 124-A n.º 1: "capital com direito de voto caibam maioritariamente" is read as a strict majority (> 1/2) of the
  voting capital held by professionals plus qualifying organisations (those whose capital and voting rights belong
  mainly to the professionals; that quality is a `Bool` per holder, aggregated by the caller as a share count).
* 124-A n.º 2: "atribuição da maioria de direitos de voto aos profissionais ali referidos" may count only the
  professionals themselves (`n2Reading.professionalsOnly`) or also the qualifying organisations of n.º 1
  (`n2Reading.withQualifyingOrgs`). `n2_readings_differ` gives a case where they disagree. Note only.

## Findings
None.

## Left out
* The deontological compatibility assessment itself (judgment).
-/

namespace Law.Acts.Lei_139_2015.P022

/-! ## Art. 118 — projeto de pacto social -/

/-- Facts of a submitted pacto social project relevant to art. 118. -/
structure PactProject where
  /-- some professional partner, manager or executive director comes from another EU/EEA State and is not inscribed in the Order -/
  euMemberNotInscribed : Bool
  /-- the certificado de admissibilidade da firma was joined -/
  firmCertificateJoined : Bool
  deriving Repr, DecidableEq

/-- Source: Lei 139/2015 [anexo] art. 118 n.º 2 (vigor 1900-01-01). General tacit-approval period: 20 business days. -/
def tacitDeadlineGeneral : Nat := 20

/-- Source: Lei 139/2015 [anexo] art. 118 n.º 3 (vigor 1900-01-01). Extended period: 40 business days. -/
def tacitDeadlineEU : Nat := 40

/-- Source: Lei 139/2015 [anexo] art. 118 n.º 2 (vigor 1900-01-01). Business-day deadline for the Order to
pronounce; 40 days (n.º 3) when a professional partner, manager or executive director from another EU/EEA
State is not inscribed in the Order (optional inscription of established providers), else 20. -/
def tacitDeadline (p : PactProject) : Nat :=
  if p.euMemberNotInscribed then tacitDeadlineEU else tacitDeadlineGeneral

/-- Source: Lei 139/2015 [anexo] art. 118 n.º 4 (vigor 1900-01-01). The project must be accompanied by the
certificado de admissibilidade da firma. -/
def projectComplete (p : PactProject) : Bool := p.firmCertificateJoined

/-- Outcome of the submission. -/
inductive Outcome
  | approvedExpressly
  | refused
  | tacitlyApproved
  | pending
  deriving Repr, DecidableEq

/-- Source: Lei 139/2015 [anexo] art. 118 n.º 1 (vigor 1900-01-01). Outcome: the conselho diretivo's express
pronouncement (`some true` = compatible / approved, `some false` = refused) given within the period decides;
with no pronouncement, n.º 2/3 tacit approval once the business days elapsed exceed the deadline. -/
def outcome (p : PactProject) (pronouncement : Option Bool) (businessDaysElapsed : Nat) : Outcome :=
  match pronouncement with
  | some true => .approvedExpressly
  | some false => .refused
  | none => if businessDaysElapsed > tacitDeadline p then .tacitlyApproved else .pending

/-- Source: Lei 139/2015 [anexo] art. 118 n.º 2 (vigor 1900-01-01). Tacit approval "para todos os efeitos legais". -/
def tacitlyApproved (p : PactProject) (pronouncement : Option Bool) (d : Nat) : Bool :=
  outcome p pronouncement d == .tacitlyApproved

/-- The EU/EEA case always has the longer period. -/
theorem eu_deadline_doubles (p : PactProject) :
    tacitDeadline p = (if p.euMemberNotInscribed then 2 else 1) * tacitDeadlineGeneral := by
  unfold tacitDeadline tacitDeadlineEU tacitDeadlineGeneral; cases p.euMemberNotInscribed <;> rfl

/-- Tacit approval is permanent in time: once reached, more silence does not undo it. -/
theorem tacit_monotone (p : PactProject) (d d' : Nat) (h : d ≤ d')
    (ht : tacitlyApproved p none d = true) : tacitlyApproved p none d' = true := by
  unfold tacitlyApproved outcome at *
  by_cases h1 : d > tacitDeadline p
  · have : d' > tacitDeadline p := by omega
    simp [this]
  · simp [h1] at ht

/-- Between business days 21 and 40 the same silence approves a purely national project but not one with a
non-inscribed EU/EEA member. -/
theorem gap_between_regimes (d : Nat) (h1 : 20 < d) (h2 : d ≤ 40) (c : Bool) :
    tacitlyApproved ⟨false, c⟩ none d = true ∧ tacitlyApproved ⟨true, c⟩ none d = false := by
  unfold tacitlyApproved outcome tacitDeadline tacitDeadlineEU tacitDeadlineGeneral
  simp only [Bool.false_eq_true, if_false, if_true]
  constructor
  · simp [h1]
  · have : ¬ d > 40 := by omega
    simp [this]

/-- Read literally, n.º 2 does not make tacit approval depend on the n.º 4 certificate. -/
theorem tacit_ignores_certificate (eu : Bool) (d : Nat) :
    tacitlyApproved ⟨eu, false⟩ none d = tacitlyApproved ⟨eu, true⟩ none d := by
  rfl

/-! ## Art. 124-A — EU/EEA professional organisations -/

/-- Holdings of a permanent representation of an EU/EEA professional organisation (share/vote counts). -/
structure ForeignOrg where
  /-- the gerente or administrador is a professional equated to a certified accountant -/
  managerIsProfessional : Bool
  /-- the organisation has share capital -/
  hasCapital : Bool
  /-- voting capital (or votes, if no capital) held by the professionals -/
  heldByProfessionals : Nat
  /-- held by other organisations whose capital and voting rights belong mainly to the professionals -/
  heldByQualifyingOrgs : Nat
  /-- total voting capital (or total votes) -/
  total : Nat
  deriving Repr, DecidableEq

/-- Two readings of "aos profissionais ali referidos" in 124-A n.º 2. -/
inductive N2Reading
  | professionalsOnly
  | withQualifyingOrgs
  deriving Repr, DecidableEq

/-- Source: Lei 139/2015 [anexo] art. 124-A n.º 1 (vigor 2024-03-01). Voting capital held mainly (> 1/2) by the
professionals and/or by qualifying organisations. -/
def capitalTest (o : ForeignOrg) : Bool :=
  decide (2 * (o.heldByProfessionals + o.heldByQualifyingOrgs) > o.total)

/-- Source: Lei 139/2015 [anexo] art. 124-A n.º 2 (vigor 2024-03-01). Without share capital, the majority of
voting rights must belong to the professionals (reading-dependent whether qualifying organisations count). -/
def votingTest (r : N2Reading) (o : ForeignOrg) : Bool :=
  match r with
  | .professionalsOnly => decide (2 * o.heldByProfessionals > o.total)
  | .withQualifyingOrgs => decide (2 * (o.heldByProfessionals + o.heldByQualifyingOrgs) > o.total)

/-- Source: Lei 139/2015 [anexo] art. 124-A n.º 1 (vigor 2024-03-01). Equated to a company of certified
accountants: manager or administrator is a professional, and the capital test (n.º 1) or, when there is no share
capital, the voting-rights test (n.º 2) holds. -/
def equatedToSociety (r : N2Reading) (o : ForeignOrg) : Bool :=
  o.managerIsProfessional && (if o.hasCapital then capitalTest o else votingTest r o)

/-- Without a professional manager there is never equation, whatever the ownership. -/
theorem manager_necessary (r : N2Reading) (o : ForeignOrg) (h : o.managerIsProfessional = false) :
    equatedToSociety r o = false := by
  simp [equatedToSociety, h]

/-- Under the wider reading, n.º 2 is exactly the n.º 1 test applied to votes. -/
theorem wide_reading_mirrors_n1 (o : ForeignOrg) :
    votingTest .withQualifyingOrgs o = capitalTest o := rfl

/-- The narrow reading is never more permissive than the wide one. -/
theorem narrow_implies_wide (o : ForeignOrg) (h : votingTest .professionalsOnly o = true) :
    votingTest .withQualifyingOrgs o = true := by
  simp [votingTest] at *; omega

/-- The readings differ: an organisation without capital whose votes are held 40/60 by professionals and a
qualifying organisation is equated only under the wide reading. -/
theorem n2_readings_differ :
    equatedToSociety .withQualifyingOrgs ⟨true, false, 40, 60, 100⟩ = true ∧
    equatedToSociety .professionalsOnly ⟨true, false, 40, 60, 100⟩ = false := by
  decide

end Law.Acts.Lei_139_2015.P022
