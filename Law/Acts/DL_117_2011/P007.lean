import Law.Common

/-!
# DL 117/2011 (Lei Orgânica do Ministério das Finanças) — batch 007

Articles formalized:
* art. 29 (serviços centralizados): two transitional milestones — the centralised provision of common
  services (art. 9 n.º 2 b)) must be implemented on 1 January 2013 (n.º 1); the services of art. 4
  a)–e), g) and j) are reorganised during 2012, and their HR/financial/patrimonial attributions must
  pass to the Secretaria-Geral by 30 September 2012 (n.º 2).
* art. 31 (legislação orgânica complementar): the organic statutes of the MF services must be
  approved within 60 days of the entry into force of DL 117/2011 (n.º 1); until those statutes enter
  into force, each service keeps being governed by its current rules (n.º 2).

Modelling choices:
* The entry into force of DL 117/2011 is a parameter: no entry-into-force article of the act was found
  in the DB (arts. 32–33 read; later articles absent). The 60 days are counted as calendar days with
  `Date.addDays`; the act sets no other counting rule.
* Art. 29 n.º 2 reads "até 30 de Setembro de 2012": the transfer date is compliant iff it is on or
  before that day. "No decurso do ano de 2012" is modelled as a date in calendar year 2012.
* Art. 31 n.º 2 is a fall-back rule: which regime governs a service on a date, given the (optional)
  date of entry into force of its new organic statute.

Triaged (organisational): arts. 9, 10, 11, 12, 13, 14, 15, 17, 18 — mission, attributions and the
composition of the governing body (head + deputies) of each MF service; no decidable condition.

Notes (not findings):
* Arts. 29 and 31 are spent transitional rules (deadlines in 2012/2013 and 60 days after 2011).
* Art. 15 n.º 2 i) and k) (DGAEP, vigor 2021-04-01) and art. 18 n.º 2 b) and h) (INA, original text)
  both assign "definir/controlar as políticas de recrutamento interno e externo" and "entidade gestora
  da mobilidade". The DB shows art. 15 in a later version (vigor 2021-04-01) and art. 18 in its original text;
  the overlap is an allocation of attributions with no decidable outcome, recorded as a note only.
* Art. 29 n.º 2 refers to art. 4 j); art. 4 h) is revoked in the current text, so the list a)–e), g),
  j) skips i) (SSAP) and h); nothing to compute from that.

Findings: none.
-/

namespace Law.Acts.DL_117_2011.P007

open Law

/-- Source: DL 117/2011 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Date on which the centralised
provision of common services (SG task of alínea b) of n.º 2 of the SG article) must be implemented. -/
def centralisedServicesDate : Date := ⟨2013, 1, 1⟩

/-- Source: DL 117/2011 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Last day for the HR, financial
and patrimonial attributions of the reorganised services to pass to the Secretaria-Geral. -/
def transferDeadline : Date := ⟨2012, 9, 30⟩

/-- Source: DL 117/2011 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Services (by letter of the list of
central services) subject to reorganisation during 2012. -/
def reorganisedServices : List Char := ['a', 'b', 'c', 'd', 'e', 'g', 'j']

/-- Source: DL 117/2011 [decreto] art. 29 n.º 2 (vigor 1900-01-01). The reorganisation must take
place "no decurso do ano de 2012". -/
def reorganisationInWindow (d : Date) : Bool := d.y == 2012

/-- Source: DL 117/2011 [decreto] art. 29 (vigor 1900-01-01). Compliance of a service's
reorganisation: the service is in the list, the reorganisation happens in 2012, the attributions are
transferred to the SG by 30 September 2012, and centralised services start no later than
1 January 2013. A service outside the list is not bound by n.º 2. -/
def art29Compliant (service : Char) (reorg transfer centralStart : Date) : Bool :=
  if service ∈ reorganisedServices then
    reorganisationInWindow reorg && decide (transfer ≤ transferDeadline) &&
      decide (centralStart ≤ centralisedServicesDate)
  else decide (centralStart ≤ centralisedServicesDate)

/-- The transfer deadline falls inside the 2012 reorganisation window and strictly before the
implementation date of centralised services: the two numbers of art. 29 are mutually consistent. -/
theorem transfer_before_centralisation :
    reorganisationInWindow transferDeadline = true ∧ transferDeadline < centralisedServicesDate := by
  decide

/-- The SSAP (art. 4 i)) is not among the services reorganised under art. 29 n.º 2. -/
theorem ssap_not_reorganised : 'i' ∉ reorganisedServices := by decide

/-- Source: DL 117/2011 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Approval period for the organic
statutes of the MF services, in days after the entry into force of DL 117/2011. -/
def organicStatutesPeriodDays : Nat := 60

/-- Source: DL 117/2011 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Last day to approve the organic
statutes, given the entry into force of the decree-law (a parameter). -/
def organicStatutesDeadline (entryIntoForce : Date) : Date :=
  entryIntoForce.addDays organicStatutesPeriodDays

/-- Source: DL 117/2011 [decreto] art. 31 n.º 1 (vigor 1900-01-01). An organic statute approved on
`approval` meets the deadline iff it is approved on or before the 60th day. -/
def organicStatuteOnTime (entryIntoForce approval : Date) : Bool :=
  decide (approval ≤ organicStatutesDeadline entryIntoForce)

/-- Regime governing an MF service on a given date. -/
inductive Regime where
  | previousRules
  | newOrganicStatute
  deriving DecidableEq, Repr

/-- Source: DL 117/2011 [decreto] art. 31 n.º 2 (vigor 1900-01-01). Until the new organic statute
enters into force (`none` = not yet in force), the service keeps its current rules. -/
def governingRegime (newStatuteInForce : Option Date) (d : Date) : Regime :=
  match newStatuteInForce with
  | some s => if s ≤ d then .newOrganicStatute else .previousRules
  | none => .previousRules

/-- Missing the 60-day deadline of n.º 1 has no consequence on the applicable regime: n.º 2 keeps
the previous rules in force for as long as no new statute is in force, whatever the date. -/
theorem no_statute_keeps_previous_rules (d : Date) :
    governingRegime none d = .previousRules := rfl

/-- Hypothetical example (date not from the DB): for an entry into force on 2011-12-16 the 60-day deadline is 2012-02-14. -/
example : organicStatutesDeadline ⟨2011, 12, 16⟩ = ⟨2012, 2, 14⟩ := by decide

end Law.Acts.DL_117_2011.P007
