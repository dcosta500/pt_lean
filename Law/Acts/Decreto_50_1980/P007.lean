import Law.Common

/-!
# CITES (Decreto 50/1980): Appendix II trade, permits, Conference of the Parties, amendments, entry into force

## Articles formalized
Decreto 50/1980 [decreto] art. IV (Appendix II export, import, re-export, introduction from the sea, one-year
bulk certificates), VI (export permit validity, formal content, copies), XI (sessions of the Conference, observers),
XV (amendments to Appendices I and II, at sessions and by postal procedure, reservations), XVI
n.ºs 2-3 (entry into force of an Appendix III list, withdrawal), XVII (amendments to the
Convention), XIX (signature windows), XXII (entry into force).

## Modelling choices and readings
* Judgments of the scientific / administrative authorities ("considere que ... não prejudica", "tenha a prova") are
  `Bool` inputs. Conditions on "espécime vivo" apply only when the specimen is live.
* Days are `Date.toDays` numbers; date-valued wrappers use `Date.ofDays`. Theorems are stated on day numbers.
* "Maioria de dois terços" of the Parties present and voting = `3 * yes ≥ 2 * (yes + no)` with abstentions excluded
  (XV n.º 1 b), n.º 2 j), XVII n.º 1). We require at least one yes/no vote: with every voter abstaining the inequality
  would hold vacuously (0 ≥ 0), which we do not read as an adoption.
* "Pelo menos um terço das Partes" (XI n.º 2, n.º 7, XVII n.º 1) = `3 * k ≥ parties`; "pelo menos metade"
  (XV n.º 2 i), j)) = `2 * k ≥ parties`; "dois terços das Partes" (XVII n.º 3) = least `k` with `3 * k ≥ 2 * parties`.
* Year/month periods (XI first session within two years, VI six-month validity, IV n.º 7 one-year period) shift the
  calendar date and compare by `Date.key`, so an end date like 31 Feb sorts just after 28/29 Feb.
* VI n.º 2 "a contar da data da expedição": read as the date the permit was issued; validity is the half-open interval
  [issue, issue + 6 months).
* XV n.º 2 f) "a emenda entrará em vigor noventa dias mais tarde": main reading counts the 90 days from the end of the
  30-day objection window; `postal_eif_readings_differ` shows the alternative (90 days from the transmission of the
  responses) is 30 days earlier. Note, not a finding.
* XXII: a State that deposited on or before the tenth instrument gets the general date of n.º 1; n.º 2 covers deposits
  strictly after it.

## Findings
* `xv_removal_none_xvi_withdrawal_after_30` (wrong reference): XVI n.º 3 says «Uma Parte que tenha
  inscrito uma espécie no anexo II poderá retirá-la por notificação escrita ao Secretariado», where
  it has to be «anexo III». The article is about Appendix III (heading «Anexo III e suas emendas»,
  n.ºs 1, 2 and 4), the only one in which a Party lists species by itself (art. II n.º 3); Appendix
  II is amended by the procedure of art. XV. Only the misprint is claimed: a Party cannot withdraw a
  species from Appendix II by itself, and n.º 3 is the rule for withdrawing one from Appendix III.
  The authentic texts of the Convention (art. XXV n.º 1) are not in the DB, so it was not checked
  whether the misprint comes from the translation or from the DB text.

## Notes (not findings)
* XI n.º 2 says «sessões extraordinárias ... pelo menos uma vez cada dois anos ... e sessões extraordinárias»: the
  first should be "ordinárias" (n.ºs 3 and 4 refer to "sessões ordinárias ... de acordo com ... parágrafo 2"). The
  biennial duty is unchanged; we model it as the regular-session rule.
* VI n.º 6 «licença de exploração» is a slip for "licença de exportação"; VI has no n.º 5 in the DB text. VI n.ºs 6
  and 7 are discretionary ("se for julgado conveniente", "quando for adequado e exequível") and are not modelled.
* IV n.º 3 (continuous monitoring, advice to limit export permits) has no decidable condition; not modelled.
* XV n.º 2 i)/j): abstentions count for the quorum but not for the majority, so a single affirmative vote can adopt
  an amendment (`postal_single_yes_adopts`), and an abstention can turn a referral into an adoption
  (`abstention_not_neutral`). This is what the text says; recorded, not a finding.
* XVI n.º 4 (copy of national laws) and XI n.ºs 3–6 (agenda, rules of procedure) are organisational.

## Left out
IV n.ºs 1 and 3; VI n.º 1, the model of anexo IV that n.º 2 refers to, and n.ºs 6–7; XI n.ºs 3–6; XV
n.º 2 a)–c), e), h) and k) (proposals, consultations and notices with no day limit); XVI n.º 1, the
reservations of n.º 2 and n.º 4.
-/

namespace Law.Acts.Decreto_50_1980.P007

open Law

/-! ## Art. IV — Appendix II trade -/

/-- Findings of the authorities of the State of export for an Appendix II specimen. -/
structure ExportFindings where
  nonDetriment : Bool        -- scientific authority: export not detrimental to survival
  legallyObtained : Bool     -- administrative authority: not obtained in breach of its laws
  isLive : Bool
  shipmentSafe : Bool        -- administrative authority: live specimen prepared and shipped safely
  deriving Repr

/-- Source: Decreto 50/1980 [decreto] art. IV n.º 2 (vigor 1900-01-01). Conditions a), b), c) for granting an
Appendix II export permit (c) only for live specimens). -/
def exportPermitGrantableII (f : ExportFindings) : Bool :=
  f.nonDetriment && f.legallyObtained && (!f.isLive || f.shipmentSafe)

/-- Source: Decreto 50/1980 [decreto] art. IV n.º 2 (vigor 1900-01-01). Export needs a permit both granted (on the
conditions above) and presented beforehand. -/
def exportAllowedII (f : ExportFindings) (granted presented : Bool) : Bool :=
  granted && presented && exportPermitGrantableII f

/-- Source: Decreto 50/1980 [decreto] art. IV n.º 4 (vigor 1900-01-01). Appendix II import needs prior presentation
of either an export permit or a re-export certificate (no import permit). -/
def importAllowedII (exportPermit reexportCert : Bool) : Bool :=
  exportPermit || reexportCert

/-- Source: Decreto 50/1980 [decreto] art. III n.º 3 (vigor 1900-01-01). For comparison: Appendix I import needs an
import permit and either an export permit or a re-export certificate. -/
def importAllowedI (importPermit exportPermit reexportCert : Bool) : Bool :=
  importPermit && (exportPermit || reexportCert)

/-- Appendix II import is strictly less demanding than Appendix I import (no import permit). -/
theorem importII_weaker_than_I :
    (∀ ip ep rc, importAllowedI ip ep rc = true → importAllowedII ep rc = true) ∧
    importAllowedII true false = true ∧ importAllowedI false true false = false := by
  refine ⟨?_, rfl, rfl⟩
  intro ip ep rc h; cases ip <;> cases ep <;> cases rc <;> simp_all [importAllowedI, importAllowedII]

/-- Source: Decreto 50/1980 [decreto] art. IV n.º 5 (vigor 1900-01-01). Re-export certificate conditions a), b):
prior import in conformity with the Convention, and safe shipment of any live specimen. -/
def reexportCertGrantableII (importedInConformity isLive shipmentSafe : Bool) : Bool :=
  importedInConformity && (!isLive || shipmentSafe)

/-- Source: Decreto 50/1980 [decreto] art. IV n.º 5 (vigor 1900-01-01). Re-export needs the certificate granted and
presented beforehand. -/
def reexportAllowedII (importedInConformity isLive shipmentSafe granted presented : Bool) : Bool :=
  granted && presented && reexportCertGrantableII importedInConformity isLive shipmentSafe

/-- Source: Decreto 50/1980 [decreto] art. IV n.º 6 (vigor 1900-01-01). Certificate for introduction from the sea,
issued by the administrative authority of the State of introduction: non-detriment (scientific authority) and
humane treatment of any live specimen. -/
def seaIntroCertGrantableII (nonDetriment isLive wellTreated : Bool) : Bool :=
  nonDetriment && (!isLive || wellTreated)

/-- Calendar date shifted by `k` years (same month and day; compared by `Date.key`). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: Decreto 50/1980 [decreto] art. IV n.º 7 (vigor 1900-01-01). A bulk certificate (total number of
specimens) for introduction from the sea may be granted on the scientific authority's opinion, after consulting the
other national scientific authorities (and international ones when appropriate), for a period not exceeding one year. -/
def bulkSeaCertAllowed (sciOpinion consultedNational consultedInternationalIfAppropriate : Bool)
    (start finish : Date) : Bool :=
  sciOpinion && consultedNational && consultedInternationalIfAppropriate &&
    decide (start ≤ finish) && decide ((finish).key ≤ (addYears start 1).key)

/-! ## Art. VI — permits and certificates -/

/-- Calendar date shifted by `k` months (day kept; compared by `Date.key`). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Source: Decreto 50/1980 [decreto] art. VI n.º 2 (vigor 1900-01-01). An export permit is valid for export only
for six months from its date: `use` in [issue, issue + 6 months). -/
def exportPermitValidOn (issue use : Date) : Bool :=
  decide (issue ≤ use) && decide (use.key < (addMonths issue 6).key)

example : exportPermitValidOn ⟨2024, 8, 31⟩ ⟨2025, 2, 28⟩ = true := by decide
example : exportPermitValidOn ⟨2024, 8, 31⟩ ⟨2025, 3, 1⟩ = false := by decide

/-- Source: Decreto 50/1980 [decreto] art. VI n.º 3 (vigor 1900-01-01). Formal content of any permit or certificate:
title of the Convention, name and stamp of the issuing administrative authority, control number. -/
def formallyComplete (hasTitle hasAuthorityNameAndStamp hasControlNumber : Bool) : Bool :=
  hasTitle && hasAuthorityNameAndStamp && hasControlNumber

/-- Source: Decreto 50/1980 [decreto] art. VI n.º 4 (vigor 1900-01-01). A copy (clearly marked as such) may replace
the original only if the copy itself says so. -/
def usableInPlaceOfOriginal (isCopy copyStipulatesOtherwise : Bool) : Bool :=
  !isCopy || copyStipulatesOtherwise

/-! ## Art. XI — Conference of the Parties -/

/-- Source: Decreto 50/1980 [decreto] art. XI n.º 1 (vigor 1900-01-01). The first session is convened no later than
two years after entry into force of the Convention. -/
def firstSessionTimely (convEIF session : Date) : Bool :=
  decide (session.key ≤ (addYears convEIF 2).key)

/-- Source: Decreto 50/1980 [decreto] art. XI n.º 2 (vigor 1900-01-01). Regular sessions at least once every two
years, unless the Conference decides otherwise. -/
def regularSessionTimely (conferenceDecidedOtherwise : Bool) (previous next : Date) : Bool :=
  conferenceDecidedOtherwise || decide (next.key ≤ (addYears previous 2).key)

/-- Source: Decreto 50/1980 [decreto] art. XI n.º 2 (vigor 1900-01-01). An extraordinary session must be convened on
the written request of at least one third of the Parties. -/
def extraordinarySessionRequired (parties writtenRequests : Nat) : Bool :=
  decide (parties ≤ 3 * writtenRequests)

/-- Observer categories of XI n.º 7. -/
inductive ObserverKind
  | international          -- international body, governmental or not
  | nationalGovernmental
  | nationalNGO (approvedByItsState : Bool)
  deriving Repr, DecidableEq

/-- Source: Decreto 50/1980 [decreto] art. XI n.º 7 (vigor 1900-01-01). A technically qualified body that informed
the Secretariat is admitted as observer unless at least one third of the Parties object, provided it is in category a)
or b) (a national NGO must be approved by its State). -/
def observerAdmitted (technicallyQualified informedSecretariat : Bool) (k : ObserverKind)
    (parties objecting : Nat) : Bool :=
  let category := match k with
    | .international | .nationalGovernmental => true
    | .nationalNGO approved => approved
  technicallyQualified && informedSecretariat && category && !decide (parties ≤ 3 * objecting)

/-- The same one-third threshold that triggers an extraordinary session blocks an observer. -/
theorem one_third_symmetry (n k : Nat) :
    extraordinarySessionRequired n k = true ↔
      observerAdmitted true true .international n k = false := by
  simp [extraordinarySessionRequired, observerAdmitted]

/-! ## Art. XV — amendments to Appendices I and II -/

/-- Source: Decreto 50/1980 [decreto] art. XV n.º 1 b) (vigor 1900-01-01). Two-thirds majority of Parties present
and voting (yes or no); abstentions not counted. -/
def twoThirds (yes no : Nat) : Bool :=
  decide (0 < yes + no) && decide (2 * (yes + no) ≤ 3 * yes)

/-- Source: Decreto 50/1980 [decreto] art. XV n.º 1 a) (vigor 1900-01-01). The proposal reaches the Secretariat at
least 150 days before the session, and the Secretariat communicates the responses at least 30 days before it. -/
def sessionProposalTimely (proposalDay responsesDay sessionDay : Nat) : Bool :=
  decide (proposalDay + 150 ≤ sessionDay) && decide (responsesDay + 30 ≤ sessionDay)

/-- Source: Decreto 50/1980 [decreto] art. XV n.º 1 c) (vigor 1900-01-01). An amendment adopted at a session enters
into force 90 days later for every Party without a reservation. -/
def sessionAmendmentEIFDay (sessionDay : Nat) : Nat := sessionDay + 90

/-- If the proposal comes 150 days ahead and the Secretariat transmits its recommendations within 60 days, the 60-day
comment period of n.º 2 d) still closes by the 30-day limit of n.º 1 a). -/
theorem session_timetable_feasible (p t s : Nat) (hp : p + 150 ≤ s) (ht : t ≤ p + 60) :
    t + 60 + 30 ≤ s := by omega

/-- Source: Decreto 50/1980 [decreto] art. XV n.º 2 d) (vigor 1900-01-01). Comments may be sent within 60 days from
the transmission of the Secretariat's recommendations. -/
def commentTimely (recommendationsDay commentDay : Nat) : Bool :=
  decide (recommendationsDay ≤ commentDay) && decide (commentDay ≤ recommendationsDay + 60)

/-- Outcome of the postal procedure of XV n.º 2. -/
inductive PostalOutcome
  | inForceAfterNoObjection
  | adopted
  | rejected
  | referredToNextSession
  deriving Repr, DecidableEq

/-- Source: Decreto 50/1980 [decreto] art. XV n.º 2 f) g) i) j) (vigor 1900-01-01). With no objection within 30 days
the amendment goes into force; otherwise a postal vote: unless yes, no and abstentions received within 60 days come
from at least half of the Parties, the proposal is referred to the next session; with that quorum it is adopted by
two thirds of those voting yes or no. -/
def postalOutcome (objection : Bool) (parties yes no abstain : Nat) : PostalOutcome :=
  if !objection then .inForceAfterNoObjection
  else if parties ≤ 2 * (yes + no + abstain) then
    (if twoThirds yes no then .adopted else .rejected)
  else .referredToNextSession

/-- Source: Decreto 50/1980 [decreto] art. XV n.º 2 f) (vigor 1900-01-01). No objection within 30 days of the
transmission of responses: entry into force 90 days later (main reading: after the 30-day window). -/
def postalNoObjectionEIFDay (responsesTransmittedDay : Nat) : Nat := responsesTransmittedDay + 30 + 90

/-- Alternative reading of n.º 2 f): 90 days from the transmission itself. -/
def postalNoObjectionEIFDayAlt (responsesTransmittedDay : Nat) : Nat := responsesTransmittedDay + 90

theorem postal_eif_readings_differ (d : Nat) :
    postalNoObjectionEIFDay d = postalNoObjectionEIFDayAlt d + 30 := by
  simp [postalNoObjectionEIFDay, postalNoObjectionEIFDayAlt]

/-- Source: Decreto 50/1980 [decreto] art. XV n.º 2 l) (vigor 1900-01-01). An amendment adopted by postal vote enters
into force 90 days after the Secretariat's notification of its acceptance. -/
def postalVoteEIFDay (notificationDay : Nat) : Nat := notificationDay + 90

/-- Source: Decreto 50/1980 [decreto] art. XV n.º 3 (vigor 1900-01-01). A reservation may be entered by written
notification to the Depositary during the 90-day period before entry into force; until withdrawn the Party is a
non-Party for trade in the species concerned. -/
def reservationTimely (periodStartDay notificationDay : Nat) : Bool :=
  decide (periodStartDay ≤ notificationDay) && decide (notificationDay < periodStartDay + 90)

/-- A timely reservation always precedes the entry into force of the amendment it targets. -/
theorem reservation_precedes_eif (s n : Nat) (h : reservationTimely s n = true) :
    n < sessionAmendmentEIFDay s := by
  simp [reservationTimely] at h; unfold sessionAmendmentEIFDay; omega

/-- Postal procedure: with 2n Parties, n responses of which one yes and the rest abstentions adopt the amendment. -/
theorem postal_single_yes_adopts (n : Nat) (h : 1 ≤ n) :
    postalOutcome true (2 * n) 1 0 (n - 1) = .adopted := by
  simp [postalOutcome, twoThirds]; omega

/-- Abstaining is not neutral: an extra abstention can turn a referral into an adoption. -/
theorem abstention_not_neutral :
    postalOutcome true 10 3 1 0 = .referredToNextSession ∧
    postalOutcome true 10 3 1 1 = .adopted := by decide

/-! ## Art. XVI — Appendix III -/

/-- Source: Decreto 50/1980 [decreto] art. XVI n.º 2 (vigor 1900-01-01). A Party's list enters Appendix III 90 days
after its communication to the Parties. -/
def annexIIIListEIFDay (communicationDay : Nat) : Nat := communicationDay + 90

/-- Source: Decreto 50/1980 [decreto] art. XVI n.º 3 (vigor 1900-01-01). A Party withdraws a species
that it listed by written notification, with no vote; effective 30 days after the communication to
the Parties. The text says «anexo II»; read as Appendix III (see Findings). -/
def xviWithdrawalEIFDay (communicationDay : Nat) : Nat := communicationDay + 30

/-- Route for removing a species from Appendix II under XV n.º 1 (session vote): adoption requires two thirds of yes
over yes + no; effective 90 days after the session. -/
def xvRemovalEIFDay (sessionDay yes no : Nat) : Option Nat :=
  if twoThirds yes no then some (sessionAmendmentEIFDay sessionDay) else none

/-- Finding (wrong reference): what «anexo II» in XVI n.º 3 would give if it were not a misprint for
«anexo III». The Conference refuses to delete a species from Appendix II (unanimous no), and the
notification under n.º 3 would still take effect after 30 days. That effect is not claimed. -/
theorem xv_removal_none_xvi_withdrawal_after_30 (s c parties : Nat) (h : 0 < parties) :
    xvRemovalEIFDay s 0 parties = none ∧ xviWithdrawalEIFDay c = c + 30 := by
  refine ⟨?_, rfl⟩
  simp [xvRemovalEIFDay, twoThirds]; omega

/-! ## Art. XVII — amendments to the Convention -/

/-- Source: Decreto 50/1980 [decreto] art. XVII n.º 1 (vigor 1900-01-01). Extraordinary session to amend the
Convention: written request by at least one third of the Parties; adoption by two thirds of those voting yes or no. -/
def conventionAmendmentAdopted (parties requests yes no : Nat) : Bool :=
  decide (parties ≤ 3 * requests) && twoThirds yes no

/-- Source: Decreto 50/1980 [decreto] art. XVII n.º 2 (vigor 1900-01-01). The proposal is communicated at least 90
days before the session. -/
def conventionProposalTimely (communicationDay sessionDay : Nat) : Bool :=
  decide (communicationDay + 90 ≤ sessionDay)

/-- Least number of deposits equal to "dois terços das Partes" (`⌈2n/3⌉`). -/
def twoThirdsCount (parties : Nat) : Nat := (2 * parties + 2) / 3

theorem twoThirdsCount_least (n : Nat) :
    2 * n ≤ 3 * twoThirdsCount n ∧ ∀ k, k < twoThirdsCount n → 3 * k < 2 * n := by
  unfold twoThirdsCount; constructor
  · omega
  · intro k hk; omega

/-- Source: Decreto 50/1980 [decreto] art. XVII n.º 3 (vigor 1900-01-01). `deposits` are the deposit days of the
approval instruments in order. A Party among the first two thirds is bound 60 days after the deposit completing two
thirds; a later Party 60 days after its own deposit; `none` if two thirds is not (yet) reached or index out of range. -/
def conventionAmendmentEIFDay (parties : Nat) (deposits : List Nat) (i : Nat) : Option Nat :=
  let k := twoThirdsCount parties
  if h : k ≤ deposits.length ∧ 0 < k ∧ i < deposits.length then
    if i < k then some (deposits[k - 1] + 60) else some (deposits[i] + 60)
  else none

example : conventionAmendmentEIFDay 9 [10, 20, 30, 40, 50, 60, 70] 0 = some 120 := by decide
example : conventionAmendmentEIFDay 9 [10, 20, 30, 40, 50, 60, 70] 6 = some 130 := by decide
example : conventionAmendmentEIFDay 9 [10, 20, 30, 40, 50] 0 = none := by decide

/-! ## Art. XIX — signature -/

inductive SignaturePlace | washington | bern
  deriving Repr, DecidableEq

/-- Source: Decreto 50/1980 [decreto] art. XIX (vigor 1900-01-01). Open for signature at Washington until
30 April 1973 and thereafter at Berne until 31 December 1974. -/
def signatureOpen (p : SignaturePlace) (d : Date) : Bool :=
  match p with
  | .washington => decide (d ≤ ⟨1973, 4, 30⟩)
  | .bern => decide (⟨1973, 4, 30⟩ < d) && decide (d ≤ ⟨1974, 12, 31⟩)

/-- On every date at most one place is open, and every date up to 31 Dec 1974 has one. -/
theorem signature_places_partition (d : Date) :
    ¬ (signatureOpen .washington d = true ∧ signatureOpen .bern d = true) ∧
    (d ≤ ⟨1974, 12, 31⟩ → signatureOpen .washington d = true ∨ signatureOpen .bern d = true) := by
  simp only [signatureOpen, LE.le, LT.lt, Date.key, Bool.and_eq_true, decide_eq_true_eq]
  simp only [Nat.le_eq, Nat.lt_eq]
  constructor
  · intro ⟨h1, h2, _⟩; omega
  · intro h; omega

/-! ## Art. XXII — entry into force -/

/-- Source: Decreto 50/1980 [decreto] art. XXII n.º 1 n.º 2 (vigor 1900-01-01). Entry into force 90 days after the
tenth deposit; for a State depositing after the tenth, 90 days after its own deposit. -/
def entryIntoForceDay (tenthDepositDay ownDepositDay : Nat) : Nat :=
  if ownDepositDay ≤ tenthDepositDay then tenthDepositDay + 90 else ownDepositDay + 90

/-- Date form of `entryIntoForceDay`. -/
def entryIntoForceDate (tenth own : Date) : Date :=
  Date.ofDays (entryIntoForceDay tenth.toDays own.toDays)

/-- No State is bound earlier than 90 days after its own deposit, nor before the general date. -/
theorem eif_lower_bounds (t o : Nat) :
    o + 90 ≤ entryIntoForceDay t o ∧ t + 90 ≤ entryIntoForceDay t o := by
  unfold entryIntoForceDay; split <;> omega

/-- The two rules meet without a gap: the date is continuous and monotone in the State's deposit day. -/
theorem eif_monotone (t o o' : Nat) (h : o ≤ o') :
    entryIntoForceDay t o ≤ entryIntoForceDay t o' := by
  unfold entryIntoForceDay; split <;> split <;> omega

end Law.Acts.Decreto_50_1980.P007
