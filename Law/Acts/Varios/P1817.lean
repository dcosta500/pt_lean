import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios, batch 1817 — land-use framework law transitional rules (Lei 31/2014), right of petition (Lei 43/1990),
# electoral register update (Lei 47/2008), dam safety regulation (DL 344/2007), State lease-for-sublease
# housing scheme (DL 38/2023), consumer protection (Lei 24/1996)

## Articles formalized
* Lei 31/2014 [corpo] art. 82 (transitional application to pending plan procedures; soil classification rules for
  municipal / intermunicipal plans started after entry into force or still pending one year later; urbanizable land
  keeps urban status until the end of the works deadline), art. 84 (entry into force 30 days after publication).
* Lei 43/1990 [corpo] art. 9 (invitation to complete, ≤ 20-day deadline, liminary filing,
  collective petitions), art. 10 (remission within 24 hours), art. 17 (30-day adhesion window, relator for
  > 100 signatories, 60-day report deadline with suspension discount, start postponed by art. 9 n.º 5, single
  30-day extension), art. 20 (20-day response deadline), art. 24 (plenary debate > 7 500 signatures or favourable
  report; 30-day scheduling), art. 24-A (committee debate for 2 500 < n ≤ 7 500), art. 26 (full publication
  ≥ 1 000 signatures).
* Lei 47/2008 [decreto] art. 3 (ex officio registration; no change of constituency except citizen-card holders;
  last remittance by the 30th day after entry into force), art. 7 (entry into force 60 days after publication,
  art. 1 / art. 13 of Lei 13/99 on the day after publication).
* DL 344/2007 [decreto] art. 3 (entry into force three months after publication); [anexo] art. 2 and art. 4 v)
  (large dam: ≥ 15 m, or ≥ 10 m with reservoir > 1 hm³), art. 4 be) (self-rescue zone: half-hour wave arrival,
  at least 5 km), art. 21 (observation plan updated at the latest 20 years after approval), art. 52 (internal
  emergency plan update triggers incl. 20 years of operation), art. 56 (classification proposal within one year,
  authority one year extendable to two, corrective-measure study deadlines 2 / 2 / 4 years).
* DL 38/2023 [decreto] art. 8 (lease duration 5 years default, ≥ 3 years; rent cap +30 %; no cap for
  public owners; two-rent caução, excluded with the premium of a private owner), art. 9 (lottery
  priorities), art. 11 (35 % effort rate), art. 22 (compatibility of the extraordinary support;
  six-month adaptation of municipal rules).
* Lei 24/1996 [corpo] art. 8 (seven working days withdrawal right for defective information; liability for
  collection costs), art. 9 (unsolicited goods; tying ban; 14-day free resolution for off-premises contracts).

Triaged: DL 38/2023 art. 1 (reference-only).

## Modelling choices and readings
* Dates: publication dates are those shown in the DB headers. "no prazo de 30 dias após a data da
  sua publicação" / "60 dias após" are read as publication + 30 / + 60 calendar days. Months and
  years use `Law.Prazos.addMonths` (CC art. 279 c)): the corresponding day, or the last one of the
  month.
* The last day of a period to do an act passes from a Sunday or holiday to the next working day (CC
  arts. 279 e) and 296, `passaFim`, `fimDoPrazo`, national calendar): Lei 43/1990 arts. 17 n.ºs 2
  and 9, 20 n.º 4 and 24 n.º 3, Lei 47/2008 art. 3 n.º 5, DL 344/2007 anexo art. 56 n.ºs 7-8, DL
  38/2023 art. 22 n.º 3 and Lei 24/1996 art. 9 n.º 8. The periods of DL 344/2007 anexo art. 56
  n.ºs 1-3 are read as periods of an administrative procedure: they also pass from a Saturday (CPA
  art. 87 f), `passaFimAdm`). The other reading of each, that the end does not move (or, for
  n.ºs 1-3, only from a Sunday or holiday), is not modelled. Regional and municipal holidays are not
  in the calendar.
* Not passed: the entries into force, the first anniversary of Lei 31/2014 art. 82 n.º 2, the works
  deadline of art. 82 n.º 3 (an input) and the 20 years of DL 344/2007 anexo arts. 21 and 52, which
  make an update compulsory once elapsed.
* Lei 31/2014 art. 82 n.º 2: "pendentes um ano após essa data" is read as still pending on the first anniversary
  of entry into force (2015-06-29).
* Lei 43/1990: art. 10 n.º 4 "24 horas" is modelled on an hour counter; the other reading, CC
  art. 279 d), takes "24 horas" as one day, so the whole of the next day is in time. "descontados os
  períodos de suspensão" (art. 17 n.º 9, art. 24 n.º 3) is an input number of discounted days. The
  art. 17 n.º 11 extension is "uma vez, por um período máximo de 30 dias", so the granted extension
  is clamped to 30.
* Lei 43/1990 art. 17 n.º 2: "num prazo de 30 dias a contar da data da admissão" fixes the last day
  and excludes no earlier adhesion to the pending petition. The other reading, a window that opens
  at admission, is not modelled.
* Lei 43/1990 art. 24-A n.º 1 requires a "relatório final pelo Deputado ao qual foi distribuído"; since 2 500 >
  100, every such petition has a mandatory relator under art. 17 n.º 5 (`committee_debate_has_relator`), so the
  two articles mesh. The thresholds of art. 24 n.º 1 a) and art. 24-A n.º 1 are disjoint and leave no gap above
  2 500 (`tiers_disjoint`, `debated_above_2500`).
* DL 344/2007 art. 56 n.º 7 and n.º 8 refer to "medidas corretivas ou procedimentos alternativos referidos no
  n.º 4", but those measures are in n.º 6 (n.º 4 is revision of the classification). The description pins down
  the measures uniquely, so this renumbering slip is a note, not a finding. n.º 8 sets study deadlines only for
  classes i and ii; art. 3 n.º 1 of the anexo (read from the DB) also has class iii, which therefore has no fixed
  study deadline (`classIII_no_study_deadline`) — consistent with the lowest damage class; note only.
* DL 344/2007 art. 56 n.º 2–3: the authority's one-year period runs from the expiry of the owner's
  one-year period, as passed (the text says "na falta de cumprimento do prazo"). The date the 2018
  amendments entered into force is a parameter; the DB dates the vigência of art. 56 at 27 April
  2018.
* DL 344/2007 art. 4 be): the distance at which the wave arrives in half an hour is an input (metres); the zone is
  the larger of that and 5 000 m.
* DL 38/2023 art. 8 n.º 5 "não podendo ... exceder 30 % do preço limite" is read as the excess over the limit being
  at most 30 % of the limit (rent ≤ 130 % of the limit). The limit itself (DL 68/2019 art. 10) is a parameter.
* DL 38/2023 art. 9 n.º 2: the drop "superior a 20 %" is tested against either reference (three preceding months
  or homologous period); it is a priority, not an eligibility condition. Art. 11 n.º 3: effort = rent / income,
  cross-multiplied (rent × 100 ≤ 35 × income).
* DL 38/2023 art. 8 n.ºs 6-8: a public owner has no ceiling, so its rent above the general limit is
  not a case of n.º 5 and the caução stays available. The other reading takes any agreed rent above
  the limit as such a case.
* DL 38/2023 art. 22 n.º 3: the start of the six-month period is not stated; it is a parameter.
* Lei 24/1996 art. 9 n.º 4: the consumer is not bound if the goods were not expressly ordered «ou»
  are not in performance of a valid contract, so pays only with both. The other reading, that either
  one is enough to owe, is not modelled.
* Lei 24/1996 art. 8 n.º 4 and art. 9 n.º 8: the text fixes the last day and no first one, so an
  earlier withdrawal is in time. The 14 days of art. 9 n.º 8 pass as in DL 24/2014 art. 10. An
  agreed period of 15 days stays 15 (CC art. 279 d) would read two weeks).
* Lei 24/1996: working days = Monday–Friday minus a holiday predicate (input). Judgment calls ("compromete a
  utilização adequada", "significativo desequilíbrio", "devidamente fundamentadas", "considere essencial") are
  Bool inputs.

## Findings
None.

## Left out
Purely descriptive definitions of DL 344/2007 art. 4 (other than v) and be)), the content of the information duty
(Lei 24/1996 art. 8 n.º 1 a)–l)) and of Lei 43/1990 art. 20 n.º 1–3, beyond the decidable conditions encoded.
The written and signed form of Lei 43/1990 art. 9 n.º 2 has no consequence in these articles.
-/

namespace Law.Acts.Varios.P1817

open Law Law.Prazos

/-! ### Shared helpers -/

/-- The end of a period of an administrative procedure, passed from a Saturday, Sunday or holiday to
the next working day. Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def passaFimAdm (fim : Date) : Date := Date.ofDays (roll calendario.opn fim.toDays)

/-- Monday–Friday and not a holiday. -/
def isBusinessDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- First working day strictly after `t` (bounded search). -/
def nextBusinessDay (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let u := t.addDays 1
    if isBusinessDay hol u then u else nextBusinessDay hol u fuel

/-- `k` working days after `t`. -/
def addBusinessDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextBusinessDay hol (addBusinessDays hol t k) 60

/-! ### Lei 31/2014 -/

/-- Publication date of Lei 31/2014 (DR n.º 104/2014, 2014-05-30, as shown in the DB header). -/
def lei31_2014_publication : Date := ⟨2014, 5, 30⟩

/-- Source: Lei 31/2014 [corpo] art. 84 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def lei31_2014_entryIntoForce : Date := lei31_2014_publication.addDays 30

example : lei31_2014_entryIntoForce = ⟨2014, 6, 29⟩ := by decide +kernel

/-- A plan procedure (elaboration, amendment or revision of a territorial plan). -/
structure PlanProcedure where
  started : Date
  /-- Start of the public discussion period, if any. -/
  publicDiscussion : Option Date
  /-- Date the procedure ended, if it has. -/
  concluded : Option Date
  /-- Intermunicipal or municipal scope. -/
  municipalScope : Bool

/-- Pending (started and not yet concluded) on date `t`. -/
def PlanProcedure.pendingOn (p : PlanProcedure) (t : Date) : Bool :=
  decide (p.started ≤ t) && match p.concluded with
    | none => true
    | some c => decide (t < c)

/-- Source: Lei 31/2014 [corpo] art. 82 n.º 1 (vigor 1900-01-01). The law applies to procedures pending at entry
into force whose public discussion period had not yet begun (and to those started afterwards). -/
def lawApplies (p : PlanProcedure) : Bool :=
  decide (lei31_2014_entryIntoForce < p.started) ||
  (p.pendingOn lei31_2014_entryIntoForce &&
    match p.publicDiscussion with
    | none => true
    | some d => decide (lei31_2014_entryIntoForce < d))

/-- Source: Lei 31/2014 [corpo] art. 82 n.º 2 (vigor 1900-01-01). Soil classification rules apply to municipal /
intermunicipal plan procedures started after entry into force or still pending one year after it. -/
def soilClassificationRulesApply (p : PlanProcedure) : Bool :=
  p.municipalScope &&
  (decide (lei31_2014_entryIntoForce < p.started) ||
    p.pendingOn (addMonths lei31_2014_entryIntoForce 12))

/-- Prior classification of a plot. -/
inductive PriorClass | urbanizavel | urbanoUrbanizacaoProgramada | other
  deriving DecidableEq, Repr

/-- Source: Lei 31/2014 [corpo] art. 82 n.º 3 (vigor 1900-01-01). Land classified as urbanizable or urban with
programmed urbanisation keeps urban status until the end of the deadline for the urbanisation works fixed in a
detailed plan, contract or prior-control act (no deadline fixed: not kept). -/
def keepsUrbanStatus (c : PriorClass) (worksDeadline : Option Date) (t : Date) : Bool :=
  match c, worksDeadline with
  | .other, _ => false
  | _, none => false
  | _, some d => decide (t ≤ d)

/-- A municipal procedure still pending on the first anniversary falls under the new soil rules whatever its
start date. -/
theorem pending_after_one_year_new_soil_rules (p : PlanProcedure) (h : p.municipalScope = true)
    (hp : p.pendingOn (addMonths lei31_2014_entryIntoForce 12) = true) :
    soilClassificationRulesApply p = true := by
  simp [soilClassificationRulesApply, h, hp]

/-! ### Lei 43/1990 — right of petition -/


/-- A written petition, as received. -/
structure Petition where
  /-- Petitioner correctly identified (for a collective petition: one signatory fully identified, art. 9 n.º 7). -/
  identified : Bool
  domicileStated : Bool
  intelligibleWithObject : Bool

/-- Source: Lei 43/1990 [corpo] art. 9 n.º 5, 7 (vigor 2007-08-29). The addressee invites completion when the
petitioner is not correctly identified and gives no domicile, or the text is unintelligible / lacks its object. -/
def mustInviteCompletion (p : Petition) : Bool :=
  (!p.identified && !p.domicileStated) || !p.intelligibleWithObject

/-- Source: Lei 43/1990 [corpo] art. 9 n.º 6 (vigor 2007-08-29). Maximum completion deadline (days). -/
def maxCompletionDays : Nat := 20

/-- Source: Lei 43/1990 [corpo] art. 9 n.º 6 (vigor 2007-08-29). The completion deadline fixed by the addressee is
lawful only if at most 20 days and accompanied by the warning of liminary filing. -/
def completionDeadlineLawful (days : Nat) (warningGiven : Bool) : Bool :=
  decide (days ≤ maxCompletionDays) && warningGiven

/-- Source: Lei 43/1990 [corpo] art. 9 n.º 2, 5, 6 (vigor 2007-08-29). Liminary filing: the deficiencies were
pointed out with a lawful deadline and not remedied in time. -/
def liminaryFiling (p : Petition) (deadlineDays : Nat) (warningGiven remediedInTime : Bool) : Bool :=
  mustInviteCompletion p && completionDeadlineLawful deadlineDays warningGiven && !remediedInTime

/-- Without a lawful invitation (deadline over 20 days or no warning), no liminary filing for deficiencies. -/
theorem no_filing_with_long_deadline (p : Petition) (d : Nat) (w r : Bool) (h : 20 < d) :
    liminaryFiling p d w r = false := by
  have : decide (d ≤ 20) = false := by simp; omega
  simp [liminaryFiling, completionDeadlineLawful, maxCompletionDays, this]

/-- Source: Lei 43/1990 [corpo] art. 10 n.º 2, 4 (vigor 2017-07-14). A petition to a central body
may be lodged with its local body when the petitioner resides in or is present in that area;
petitions so lodged are forwarded by registered post within 24 hours of delivery, counted by the
hour; under CC art. 279 d) "24 horas" would be one day. -/
def remissionTimely (deliveredHour sentHour : Nat) : Bool := decide (sentHour ≤ deliveredHour + 24)

/-- Source: Lei 43/1990 [corpo] art. 17 n.º 2 (vigor 2020-10-30). Adhesion to a pending petition is
admitted within 30 days of admission, the last one passing from a Sunday or holiday, by written
declaration of a titular of the right with the art. 6 n.º 3 identification. -/
def adhesionAdmissible (admission declaration : Date) (titularIdentified writtenDeclaration : Bool) : Bool :=
  titularIdentified && writtenDeclaration && decide (declaration ≤ fimDoPrazo admission 30)

/-- Admitted on 1 May 2026, the thirty days end on Sunday the 31st: Monday, 1 June, is in time. A
declaration made before the admission is in time too. -/
example : adhesionAdmissible ⟨2026, 5, 1⟩ ⟨2026, 6, 1⟩ true true = true ∧
    adhesionAdmissible ⟨2026, 5, 1⟩ ⟨2026, 4, 30⟩ true true = true := by
  decide +kernel

/-- Source: Lei 43/1990 [corpo] art. 17 n.º 5, 13 (vigor 2020-10-30). A relator is mandatory for petitions signed
by more than 100 citizens; without a relator the procedure ends with the admissibility note. -/
def relatorMandatory (signatures : Nat) : Bool := decide (100 < signatures)

/-- Grounds for the single extension of the report deadline (art. 17 n.º 11 a)–d)). -/
structure ExtensionGrounds where
  joinedPetitions : Bool
  essentialReplyPending : Bool
  hearingPetitioners : Bool
  conciliation : Bool

def ExtensionGrounds.any (g : ExtensionGrounds) : Bool :=
  g.joinedPetitions || g.essentialReplyPending || g.hearingPetitioners || g.conciliation

/-- Source: Lei 43/1990 [corpo] art. 17 n.º 9, 11 (vigor 2020-10-30). Length (days) of the report period: 60 days,
plus discounted suspension days, plus a single extension of at most 30 days on the relator's request on one of
the grounds a)–d). -/
def reportPeriodDays (suspensionDays : Nat) (extensionRequested : Bool) (g : ExtensionGrounds)
    (extensionDays : Nat) : Nat :=
  60 + suspensionDays + (if extensionRequested && g.any then min extensionDays 30 else 0)

/-- Source: Lei 43/1990 [corpo] art. 17 n.º 9, 10 (vigor 2020-10-30). The report period starts at
admission, or, when completion was invited under art. 9 n.º 5, on the date the deficiencies were
remedied; the last day passes from a Sunday or holiday. -/
def reportDeadline (admission : Date) (remedied : Option Date) (suspensionDays : Nat)
    (extensionRequested : Bool) (g : ExtensionGrounds) (extensionDays : Nat) : Date :=
  let start := match remedied with
    | none => admission
    | some r => r
  fimDoPrazo start (reportPeriodDays suspensionDays extensionRequested g extensionDays)

/-- Admitted on 1 April 2026, the sixty days end on Sunday, 31 May, so on 1 June. -/
example : reportDeadline ⟨2026, 4, 1⟩ none 0 false ⟨false, false, false, false⟩ 0 =
    ⟨2026, 6, 1⟩ := by
  decide +kernel

/-- The report period never exceeds 90 days plus discounted suspensions. -/
theorem reportPeriod_le (s : Nat) (r : Bool) (g : ExtensionGrounds) (e : Nat) :
    reportPeriodDays s r g e ≤ 90 + s := by
  unfold reportPeriodDays
  split <;> omega

/-- Source: Lei 43/1990 [corpo] art. 20 n.º 4 (vigor 2007-08-29). Entities must comply with the
committee's request within at most 20 days, with priority over other services; the last day passes
from a Sunday or holiday. -/
def committeeRequestComplied (requested complied : Date) : Bool :=
  decide (complied ≤ fimDoPrazo requested 20)

/-- Asked on 4 May 2026, the twentieth day is Sunday the 24th: Monday the 25th is in time. -/
example : committeeRequestComplied ⟨2026, 5, 4⟩ ⟨2026, 5, 25⟩ = true := by
  decide +kernel

/-- Source: Lei 43/1990 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Plenary debate: more than 7 500 signatures, or a
reasoned report favourable to plenary debate. -/
def plenaryDebate (signatures : Nat) (favourableReport : Bool) : Bool :=
  decide (7500 < signatures) || favourableReport

/-- Source: Lei 43/1990 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Scheduling in plenary within 30
days of sending to the President, plus discounted days (suspension, or no plenary for over a week);
the last day passes from a Sunday or holiday. -/
def plenarySchedulingDeadline (sent : Date) (discountedDays : Nat) : Date :=
  fimDoPrazo sent (30 + discountedDays)

/-- Sent on 1 May 2026, the thirty days end on Sunday the 31st, so on 1 June. -/
example : plenarySchedulingDeadline ⟨2026, 5, 1⟩ 0 = ⟨2026, 6, 1⟩ := by
  decide +kernel

/-- Source: Lei 43/1990 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Scheduling order: by admission, except where the
report recommends urgent scheduling. `true` when petition `a` goes before petition `b`. -/
def scheduledBefore (admA admB : Date) (urgentA urgentB : Bool) : Bool :=
  (urgentA && !urgentB) || (urgentA == urgentB && decide (admA < admB))

/-- Source: Lei 43/1990 [corpo] art. 24-A n.º 1 (vigor 2020-10-30). Debate in the competent committee for petitions
signed by more than 2 500 and up to 7 500 citizens. -/
def committeeDebate (signatures : Nat) : Bool := decide (2500 < signatures) && decide (signatures ≤ 7500)

/-- Source: Lei 43/1990 [corpo] art. 26 n.º 1, 2 (vigor 1900-01-01). Full publication (with reports) in the DAR:
at least 1 000 signatures, or publication ordered by the President on the committee's deliberation. -/
def publishedInFull (signatures : Nat) (orderedByPresident : Bool) : Bool :=
  decide (1000 ≤ signatures) || orderedByPresident

/-- The signature tiers of art. 24 n.º 1 a) and art. 24-A n.º 1 do not overlap. -/
theorem tiers_disjoint (n : Nat) : ¬ (decide (7500 < n) = true ∧ committeeDebate n = true) := by
  simp [committeeDebate]; omega

/-- Above 2 500 signatures a petition is always debated, in plenary or in committee. -/
theorem debated_above_2500 (n : Nat) (h : 2500 < n) (fav : Bool) :
    plenaryDebate n fav = true ∨ committeeDebate n = true := by
  by_cases h' : 7500 < n
  · left; simp [plenaryDebate, h']
  · right; simp [committeeDebate]; omega

/-- A committee-debated petition always has a mandatory relator (art. 17 n.º 5) — needed by art. 24-A n.º 1's
"relatório final pelo Deputado" — and is published in full (art. 26). -/
theorem committee_debate_has_relator (n : Nat) (h : committeeDebate n = true) (o : Bool) :
    relatorMandatory n = true ∧ publishedInFull n o = true := by
  simp [committeeDebate] at h
  simp [relatorMandatory, publishedInFull]; omega

/-! ### Lei 47/2008 -/

/-- Publication date of Lei 47/2008 (DR n.º 165/2008, 2008-08-27, as shown in the DB header). -/
def lei47_2008_publication : Date := ⟨2008, 8, 27⟩

/-- Source: Lei 47/2008 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def lei47_2008_entryIntoForce : Date := lei47_2008_publication.addDays 60

/-- Source: Lei 47/2008 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The new art. 13 of Lei 13/99 (art. 1) enters into
force on the day after publication. -/
def lei47_2008_art13EntryIntoForce : Date := lei47_2008_publication.addDays 1

example : lei47_2008_entryIntoForce = ⟨2008, 10, 26⟩ := by decide +kernel

/-- Source: Lei 47/2008 [decreto] art. 3 n.º 5 (vigor 1900-01-01). Last remittance to DGAI by the
registration committees: up to the 30th day after entry into force, passing from a Sunday or
holiday. -/
def lastRemittanceDeadline : Date := fimDoPrazo lei47_2008_entryIntoForce 30

example : lastRemittanceDeadline = ⟨2008, 11, 25⟩ := by decide +kernel

/-- Source: Lei 47/2008 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Ex officio integration in the BDRE: Portuguese
citizen resident in the national territory with a valid identity card, not registered by entry into force. -/
def exOfficioRegistration (portuguese residentInTerritory validIdCard registered : Bool) : Bool :=
  portuguese && residentInTerritory && validIdCard && !registered

/-- Source: Lei 47/2008 [decreto] art. 3 n.º 4 (vigor 1900-01-01). The interconnection never changes the
constituency, except for citizen-card holders, registered in the constituency of their card address. Returns the
constituency after interconnection. -/
def constituencyAfterInterconnection (current cardAddress : Nat) (hasCitizenCard : Bool) : Nat :=
  if hasCitizenCard then cardAddress else current

/-! ### DL 344/2007 — dam safety regulation -/

/-- Publication date of DL 344/2007 (DR n.º 198/2007, 2007-10-15, as shown in the DB header). -/
def dl344_2007_publication : Date := ⟨2007, 10, 15⟩

/-- Source: DL 344/2007 [decreto] art. 3 (vigor 1900-01-01). Entry into force three months after publication. -/
def dl344_2007_entryIntoForce : Date := addMonths dl344_2007_publication 3

example : dl344_2007_entryIntoForce = ⟨2008, 1, 15⟩ := by decide +kernel

/-- Source: DL 344/2007 [anexo] art. 2 n.º 1 (vigor 2018-04-27). Source: DL 344/2007 [anexo] art. 4 v)
(vigor 2018-04-27). Large dam (scope of the regulation): height ≥ 15 m (lowest foundation level to crest), or
height ≥ 10 m with reservoir capacity > 1 hm³. Heights in cm, capacity in m³. -/
def largeDam (heightCm capacityM3 : Nat) : Bool :=
  decide (1500 ≤ heightCm) || (decide (1000 ≤ heightCm) && decide (1000000 < capacityM3))

/-- Being a large dam is monotone in height and capacity. -/
theorem largeDam_mono (h h' c c' : Nat) (hh : h ≤ h') (hc : c ≤ c') (H : largeDam h c = true) :
    largeDam h' c' = true := by
  simp [largeDam] at *; omega

/-- Source: DL 344/2007 [anexo] art. 4 be) (vigor 2018-04-27). Self-rescue zone length (m): distance at which the
flood wave arrives in half an hour, with a minimum of 5 km. -/
def selfRescueZoneM (halfHourArrivalDistanceM : Nat) : Nat := max halfHourArrivalDistanceM 5000

theorem selfRescueZone_ge_5km (d : Nat) : 5000 ≤ selfRescueZoneM d := by
  unfold selfRescueZoneM; omega

/-- Source: DL 344/2007 [anexo] art. 21 n.º 1 (vigor 1900-01-01). The observation plan is updated whenever justified
and compulsorily 20 years after its approval: latest date of the compulsory update. -/
def observationPlanUpdateDue (approved : Date) : Date := addMonths approved 240

/-- Source: DL 344/2007 [anexo] art. 21 n.º 1, 2 (vigor 1900-01-01). Update needed on `t`: justified by the life of
the work, exceptional occurrences or observation results, or 20 years since approval; promoted by the owner and
approved by the Authority. -/
def observationPlanUpdateRequired (approved t : Date) (justified : Bool) : Bool :=
  justified || decide (observationPlanUpdateDue approved ≤ t)

/-- Source: DL 344/2007 [anexo] art. 52 n.º 1 (vigor 2018-04-27). The owner must update the internal emergency plan
after an accident, significant changes in valley occupation, new information from exercises or knowledge, or after
20 years of operation (operation start given). -/
def internalEmergencyPlanUpdateRequired (operationStart t : Date)
    (accident valleyChange newInformation : Bool) : Bool :=
  accident || valleyChange || newInformation || decide (addMonths operationStart 240 ≤ t)

/-- Dam class (anexo art. 3 n.º 1: classes I, II, III by decreasing damage). -/
inductive DamClass | I | II | III
  deriving DecidableEq, Repr

/-- Phase of the dam at the time of the amendments. -/
inductive DamPhase | construction | firstFilling | operation
  deriving DecidableEq, Repr

/-- Source: DL 344/2007 [anexo] art. 56 n.º 1 (vigor 2018-04-27). The owner submits the proposed
class within at most one year of the entry into force of the amendments (date a parameter), the end
passing as in `passaFimAdm`. -/
def classProposalDeadline (amendmentsInForce : Date) : Date :=
  passaFimAdm (addMonths amendmentsInForce 12)

/-- Source: DL 344/2007 [anexo] art. 56 n.º 2, 3 (vigor 2018-04-27). Failing the owner's proposal,
the Authority classifies within one year of the expiry of the owner's period, extendable once,
exceptionally and on reasoned grounds, by an equal period, to at most two years. The end passes as
in `passaFimAdm`. -/
def authorityClassificationDeadline (amendmentsInForce : Date) (extended : Bool) : Date :=
  passaFimAdm (addMonths (classProposalDeadline amendmentsInForce) (if extended then 24 else 12))

/-- In force on 27 April 2018, the owner's year ends on Saturday, 27 April 2019, so on Monday the
29th; the Authority's year runs from that day. -/
example : classProposalDeadline ⟨2018, 4, 27⟩ = ⟨2019, 4, 29⟩ ∧
    authorityClassificationDeadline ⟨2018, 4, 27⟩ false = ⟨2020, 4, 29⟩ ∧
    authorityClassificationDeadline ⟨2018, 4, 27⟩ true = ⟨2021, 4, 29⟩ := by
  decide +kernel

/-- Source: DL 344/2007 [anexo] art. 56 n.º 6, 7, 8 (vigor 2018-04-27). Deadline in years, from the Authority's
approval, for the corrective measures / alternative procedures: construction 2 years (study and implementation);
first filling or operation: class I 2 years, class II 4 years (study); class III none. -/
def correctiveStudyYears : DamPhase → DamClass → Option Nat
  | .construction, _ => some 2
  | _, .I => some 2
  | _, .II => some 4
  | _, .III => none

/-- Under n.º 8 a class III dam in first filling or operation has no fixed study deadline. -/
theorem classIII_no_study_deadline (p : DamPhase) (hp : p ≠ .construction) :
    correctiveStudyYears p .III = none := by
  cases p <;> simp_all [correctiveStudyYears]

/-- Source: DL 344/2007 [anexo] art. 56 n.º 7, 8, 10 (vigor 2018-04-27). Non-compliance on `t`
(after approval on `approved`) exposes the owner to the Authority's measures, including suspension
of operation. The last day passes from a Sunday or holiday. -/
def correctiveDeadlineMissed (p : DamPhase) (c : DamClass) (approved t : Date) (done : Bool) : Bool :=
  match correctiveStudyYears p c with
  | none => false
  | some y => !done && decide (passaFim (addMonths approved (12 * y)) < t)

/-- Approved on 22 March 2024, class I: the two years end on Sunday, 22 March 2026, so nothing is
missing on Monday the 23rd. -/
example : correctiveDeadlineMissed .operation .I ⟨2024, 3, 22⟩ ⟨2026, 3, 23⟩ false = false ∧
    correctiveDeadlineMissed .operation .I ⟨2024, 3, 22⟩ ⟨2026, 3, 24⟩ false = true := by
  decide +kernel

/-! ### DL 38/2023 — lease-for-sublease scheme -/

/-- Source: DL 38/2023 [decreto] art. 8 n.º 2, 3 (vigor 1900-01-01). Lease duration in years: 5 by default
(renewed automatically for equal periods unless opposed), and never below 3. `none` = invalid stipulation. -/
def leaseDurationYears (stipulated : Option Nat) : Option Nat :=
  match stipulated with
  | none => some 5
  | some y => if 3 ≤ y then some y else none

/-- Source: DL 38/2023 [decreto] art. 8 n.º 4, 5, 6 (vigor 1900-01-01). Rent paid by IHRU is lawful: public owner,
no ceiling; otherwise within the general limit for typology and municipality (parameter), or above it by agreement
by at most 30 % of the limit. -/
def leaseRentLawful (publicOwner : Bool) (limit rent : Cents) : Bool :=
  publicOwner || decide (rent * 100 ≤ limit * 130)

/-- Rent agreed above the limit (art. 8 n.º 5). -/
def aboveLimit (limit rent : Cents) : Bool := decide (limit < rent)

/-- Source: DL 38/2023 [decreto] art. 8 n.ºs 6-8 (vigor 1900-01-01). Caução of two rents, when the
owner proves investment needs (rehabilitation, adaptation); a private owner has none when the rent
exceeds the limit under n.º 5, a public one has no ceiling (n.º 6). The rent is then frozen. Returns
the caução paid (0 if none). -/
def caucao (publicOwner provenInvestmentNeed : Bool) (limit rent : Cents) : Cents :=
  if provenInvestmentNeed && (publicOwner || !aboveLimit limit rent) then 2 * rent else 0

/-- A public owner with a limit of 500 € and a rent of 800 € gets 1 600 €. -/
example : caucao true true 50000 80000 = 160000 ∧ caucao false true 50000 80000 = 0 := by
  decide +kernel

/-- A private owner's lawful rent never exceeds 130 % of the limit. -/
theorem private_rent_le_130 (limit rent : Cents) (h : leaseRentLawful false limit rent = true) :
    rent * 100 ≤ limit * 130 := by
  simpa [leaseRentLawful] using h

/-- For a private owner, the premium above the limit and the caução are mutually exclusive. -/
theorem private_caucao_excludes_premium (inv : Bool) (limit rent : Cents)
    (h : aboveLimit limit rent = true) : caucao false inv limit rent = 0 := by
  simp [caucao, h]

/-- An applicant household for the lottery. -/
structure Applicant where
  age : Nat
  singleParent : Bool
  /-- Monthly income now and in the two reference periods (cents). -/
  incomeNow : Cents
  incomePrev3Months : Cents
  incomeHomologous : Cents

/-- Income drop above 20 % against reference `r` (cross-multiplied). -/
def dropAbove20 (now r : Cents) : Bool := decide (now * 100 < r * 80)

/-- Source: DL 38/2023 [decreto] art. 9 n.º 1, 2 (vigor 1900-01-01). Priority in the IHRU lottery: young people up
to 35, single-parent families, or an income drop above 20 % against the three preceding months or the homologous
period of the previous year. -/
def lotteryPriority (a : Applicant) : Bool :=
  decide (a.age ≤ 35) || a.singleParent ||
  dropAbove20 a.incomeNow a.incomePrev3Months || dropAbove20 a.incomeNow a.incomeHomologous

/-- Source: DL 38/2023 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Eligible for a dwelling only if the rent fixed
by IHRU is at most 35 % of the household's average monthly income (effort rate ≤ 35 %). -/
def subleaseEligible (avgMonthlyIncome rent : Cents) : Bool := decide (rent * 100 ≤ avgMonthlyIncome * 35)

/-- Eligibility is monotone in income. -/
theorem subleaseEligible_mono (i i' r : Int) (hi : i ≤ i')
    (h : subleaseEligible i r = true) : subleaseEligible i' r = true := by
  unfold subleaseEligible at *
  have h1 : r * 100 ≤ i * 35 := of_decide_eq_true h
  have h2 : r * 100 ≤ i' * 35 := by omega
  exact decide_eq_true h2

/-- Source: DL 38/2023 [decreto] art. 22 n.º 1, 2 (vigor 1900-01-01). The extraordinary support of DL 20-B/2023
neither bars new municipal rent / mortgage support nor ends (or forces repayment of) existing municipal support.
Returns whether the municipal support may be granted / kept. -/
def municipalSupportStands (eligibleUnderMunicipalRules : Bool) (_receivesExtraordinarySupport : Bool) : Bool :=
  eligibleUnderMunicipalRules

/-- Source: DL 38/2023 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Contrary municipal regulations
may be adapted within six months (start a parameter), the last day passing from a Sunday or holiday;
supports granted in that period are kept. -/
def municipalAdaptationDeadline (start : Date) : Date := passaFim (addMonths start 6)

/-- From 7 December 2025 the six months end on Sunday, 7 June 2026, so on Monday the 8th. -/
example : municipalAdaptationDeadline ⟨2025, 12, 7⟩ = ⟨2026, 6, 8⟩ := by
  decide +kernel

/-! ### Lei 24/1996 — consumer protection -/

/-- Source: Lei 24/1996 [corpo] art. 8 n.º 4 (vigor 2022-05-28). Missing, insufficient, illegible or
ambiguous information that compromises adequate use gives a withdrawal right within seven working
days of receipt of the good or of the conclusion of the service contract. An earlier withdrawal is
in time too. -/
def withdrawalTimely (hol : Date → Bool) (informationDefectCompromisesUse : Bool)
    (receiptOrContract exercised : Date) : Bool :=
  informationDefectCompromisesUse && decide (exercised ≤ addBusinessDays hol receiptOrContract 7)

/-- A withdrawal of 8 May 2026, before the good is received on the 10th, is in time. -/
example : withdrawalTimely (fun _ => false) true ⟨2026, 5, 10⟩ ⟨2026, 5, 8⟩ = true := by
  decide +kernel

/-- Source: Lei 24/1996 [corpo] art. 8 n.º 5, 7 (vigor 2022-05-28). A supplier who breached the duty to inform
about the consequences of non-payment bears the court costs of collecting the debt. -/
def supplierBearsCollectionCosts (informedOfNonPaymentConsequences : Bool) : Bool :=
  !informedOfNonPaymentConsequences

/-- Source: Lei 24/1996 [corpo] art. 9 n.º 4 (vigor 2023-07-05). The consumer owes nothing for goods
or services not previously and expressly ordered, or not in performance of a valid contract (and
bears no return cost or risk): payment needs both. -/
def consumerMustPay (expresslyOrdered validContract : Bool) : Bool :=
  expresslyOrdered && validContract

/-- Ordered, but under a void contract: nothing to pay. -/
example : consumerMustPay true false = false := by
  decide +kernel

/-- Source: Lei 24/1996 [corpo] art. 9 n.º 6 (vigor 2023-07-05). Tying the supply of one good or service to the
purchase of another is prohibited. -/
def tyingLawful (conditionedOnOtherPurchase : Bool) : Bool := !conditionedOnOtherPurchase

/-- Source: Lei 24/1996 [corpo] art. 9 n.º 8 (vigor 2023-07-05). Contracts concluded on the
supplier's initiative off premises or by correspondence: free resolution within 14 days
(DL 24/2014), without prejudice to more favourable regimes (`otherDays`). The last day passes from a
Sunday or holiday, and an earlier resolution is in time. -/
def freeResolutionTimely (offPremisesSupplierInitiative : Bool) (start exercised : Date)
    (otherDays : Nat) : Bool :=
  offPremisesSupplierInitiative && decide (exercised ≤ passaFim (start.addDays (max 14 otherDays)))

/-- From 17 May 2026 the 14 days end on Sunday the 31st, so 1 June is in time; so is a resolution
sent before the good arrives. -/
example : freeResolutionTimely true ⟨2026, 5, 17⟩ ⟨2026, 6, 1⟩ 0 = true ∧
    freeResolutionTimely true ⟨2026, 5, 10⟩ ⟨2026, 5, 8⟩ 0 = true := by
  decide +kernel

end Law.Acts.Varios.P1817
