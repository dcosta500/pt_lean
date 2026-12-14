import Law.Common

/-!
# Lei 98/2015 (RJOC, annex), batch 002: used precious-metal dealers, precautionary measures, accessory sanctions

## Articles formalized
Annex ([anexo]): art. 66 n.ºs 5-9 (weekly lists, 20-day hold, consultation, 5-year retention, offence class),
art. 67 (security system, 90-day image retention, offence class), art. 69 (notice before melting, 20-day wait, 3-year
e-mail register, offence classes), art. 74 (importation by private persons, presumption of own consumption), art. 92
(accessory ban for listed crimes, 2 to 10 years; breach of the ban), art. 93 (precautionary measures: who may order
what, 72 hours, withdrawal grounds, duration), art. 94 (deposit for expert examination, 10-day collection), art. 95
(which authority investigates and decides; offence for false or missing information), art. 97 (accessory sanctions,
their limits and when they are available), art. 101 (unclaimed articles lost to the State, notice of the sale),
art. 106 n.º 2 (annual report deadline), art. 108 n.º 2 (default deadline of 20 working days).

## Modelling choices and readings
* Dates are `Law.Date`. "Prazo de N dias a contar de X" ends on `X + N` (inclusive); a breach exists only strictly
  after it. Years are added by keeping month and day (a 29 February compares by key, so the error is at most a day).
* Art. 66 n.º 6 and art. 69 n.º 2: "só podem ser alterados ou alienados decorridos 20 dias a contar da entrega" is read
  as: allowed on or after the day `entrega + 20` (the 20 days have then elapsed). Art. 69 n.º 1 ("prazo mínimo de 20 dias
  da data prevista para a fundição") is read the same way: notice at least 20 days before the date of melting.
* Art. 66 n.º 5 "semanalmente": consecutive lists must be delivered at most 7 days apart.
* Art. 67 n.º 3 "o prazo de preservação ... é de 90 dias" is read as a minimum (`art67n3Compliant`); the reading as an
  exact period, which the data-protection reference in n.º 2 could suggest, is `art67n3CompliantExact`
  (`art67n3_readings_differ`).
* Art. 74 n.º 3 "salvo motivo devidamente justificado": the presumption of own consumption does not operate when a
  justified reason is shown (input `justifiedReason`, a judgment).
* Art. 92 n.º 1 is a faculty of the court ("pode ser condenado"); we only decide whether it is available and whether
  the length is inside 2 to 10 years (24 to 120 months). The conditions are named inputs. Crimes of the Penal Code are
  `(number, hasLetterA)`, so 227.º-A is `(227, true)`.
* Art. 93 n.º 2 "fortes indícios ... ou em caso de flagrante delito": flagrante delito is read as covering any crime
  (not only the four listed). "Autoridades policiais" is the `police` authority.
* Art. 93 n.º 3: the cap of 72 hours after the facts is encoded; "no mais curto prazo possível" is judgment.
* Art. 97 durations are in months: b) 24 to 120, c) at most 24, d) at most 60. "até" is read as a positive duration
  up to the limit.
* Art. 97 n.º 3 b) and n.º 4 "mais de duas vezes" is read as three or more erroneous valuations.
* Art. 101 n.º 1: the year runs from the presentation, or, when a decision allowing collection is notified, from that
  notification (input `notified`). An article is lost strictly after the anniversary.
* Art. 108 n.º 2: "dias úteis" depends on a calendar (parameter `isBusinessDay`). The text says "presente
  decreto-lei" although the act is a Lei; read as the RJOC.
* The coima frames are in the RJCE, not in this act: offence classes are returned as `Gravity`.

## Findings
None claimed. Observation (not a finding, because the RJCE, which may contain a general rule on who decides, is not in
the database): `art95_pj_instructs_but_nobody_decides_art66n8` shows that art. 95 n.º 5 makes the Polícia Judiciária
investigate breaches of art. 66 n.º 8, but n.º 8 names only Contrastaria, ASAE and AT as deciders and n.º 9 omits
art. 66 n.º 8.

## Left out
Art. 66 n.º 7 beyond the list of authorities, art. 67 n.ºs 1 and 2 beyond the yes/no of the system (their content is in
Lei 34/2013 and Portaria 273/2013), art. 93 n.º 6 (appeal always available), art. 94 n.º 3, art. 97 n.ºs 7 and 8,
art. 101 n.ºs 3 and 4, art. 106 n.ºs 1 and 3.
-/

namespace Law.Acts.Lei_98_2015.P002

open Law

/-- Classes of economic offence ("contraordenação económica"); the coima frames are in the RJCE. -/
inductive Gravity where
  | leve
  | grave
  | muitoGrave
  deriving DecidableEq, Repr

/-- Authorities named in this batch. `police` stands for "autoridades policiais" (including the PJ). -/
inductive Authority where
  | asae
  | incm
  | at
  | pj
  | police
  | ministerioPublico
  | contrastaria
  | other
  deriving DecidableEq, Repr

/-- A date `n` years later (same month and day). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-! ### Article 66 -/

/-- Source: Lei 98/2015 [anexo] art. 66 n.º 5 (vigor 2021-07-28). A weekly list of purchase and sale records of used
precious-metal articles is on time if delivered at most 7 days after the previous one, by post, fax or e-mail, to the
PJ department of the establishment's area, complete and in the approved model. -/
def art66n5Compliant (previousDelivery delivery : Date) (allowedChannel rightDepartment complete approvedModel : Bool) :
    Bool :=
  delivery ≤ previousDelivery.addDays 7 && allowedChannel && rightDepartment && complete && approvedModel

/-- Source: Lei 98/2015 [anexo] art. 66 n.º 6 (vigor 2021-07-28). Articles acquired may be altered or sold only once 20
days have elapsed since the lists were delivered: `today` is on or after `delivery + 20`. -/
def art66n6MayAlterOrSell (delivery today : Date) : Bool := delivery.addDays 20 ≤ today

/-- Source: Lei 98/2015 [anexo] art. 66 n.º 7 (vigor 2021-07-28). Consultation of the lists is authorised for the
police, ASAE, INCM and the Ministério Público, for diligences within their attributions. -/
def art66n7MayConsult (who : Authority) (withinAttributions : Bool) : Bool :=
  (who == .police || who == .pj || who == .asae || who == .incm || who == .ministerioPublico) && withinAttributions

/-- Source: Lei 98/2015 [anexo] art. 66 n.º 8 (vigor 2021-07-28). The lists must be kept for five years: they are kept
at least until the fifth anniversary of their creation. -/
def art66n8Compliant (created keptUntil : Date) : Bool := addYears created 5 ≤ keptUntil

/-- Duties of art. 66 and art. 69 that the RJOC sanctions or allocates by number. -/
inductive Duty where
  | art66n5
  | art66n6
  | art66n8
  | art69n1
  | art69n2
  | art69n3
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 98/2015 [anexo] art. 66 n.º 9 (vigor 2021-07-28). Breach of art. 66 n.ºs 5, 6 or 8 is a very serious
economic offence. -/
def art66n9Gravity : Duty → Option Gravity
  | .art66n5 | .art66n6 | .art66n8 => some .muitoGrave
  | _ => none

/-! ### Article 67 -/

/-- Source: Lei 98/2015 [anexo] art. 67 n.º 1 (vigor 2021-07-28). Premises where used precious-metal articles are shown
and traded must adopt the mandatory security systems, in particular video surveillance of entrances and exits. -/
def art67n1Compliant (mandatorySystemsAdopted videoSurveillanceAtEntriesAndExits : Bool) : Bool :=
  mandatorySystemsAdopted && videoSurveillanceAtEntriesAndExits

/-- Source: Lei 98/2015 [anexo] art. 67 n.º 3 (vigor 2021-07-28). Video images are preserved for 90 days (read as a
minimum). -/
def art67n3Compliant (daysPreserved : Nat) : Bool := 90 ≤ daysPreserved

/-- Source: Lei 98/2015 [anexo] art. 67 n.º 3 (vigor 2021-07-28). The other reading: the period is exactly 90 days. -/
def art67n3CompliantExact (daysPreserved : Nat) : Bool := daysPreserved == 90

/-- Source: Lei 98/2015 [anexo] art. 67 n.º 4 (vigor 2021-07-28). Breach of n.º 1 or n.º 3 is a serious economic
offence. -/
def art67n4Offence (mandatorySystemsAdopted videoSurveillanceAtEntriesAndExits : Bool) (daysPreserved : Nat) :
    Option Gravity :=
  if art67n1Compliant mandatorySystemsAdopted videoSurveillanceAtEntriesAndExits && art67n3Compliant daysPreserved
  then none else some .grave

/-- The two readings of art. 67 n.º 3 differ exactly when images are kept longer than 90 days. -/
theorem art67n3_readings_differ : art67n3Compliant 120 = true ∧ art67n3CompliantExact 120 = false := by decide

/-! ### Article 69 -/

/-- Source: Lei 98/2015 [anexo] art. 69 n.º 1 (vigor 2021-07-28). Notice of intended melting sent to the PJ e-mail,
identifying the articles and the melter, at least 20 days before the planned date of melting. -/
def art69n1Compliant (notice plannedMelting : Date) (toPJEmail identifiesArticles informsMelter approvedMode : Bool) :
    Bool :=
  notice.addDays 20 ≤ plannedMelting && toPJEmail && identifiesArticles && informsMelter && approvedMode

/-- Source: Lei 98/2015 [anexo] art. 69 n.º 2 (vigor 2021-07-28). Articles may not be melted before the 20 days of
art. 66 n.º 6 (counted from delivery of the lists) have elapsed. -/
def art69n2MayMelt (listDelivery meltingDate : Date) : Bool := art66n6MayAlterOrSell listDelivery meltingDate

/-- Source: Lei 98/2015 [anexo] art. 69 n.º 3 (vigor 2021-07-28). The register of the e-mails is kept up to date for
three years. -/
def art69n3Compliant (created keptUntil : Date) : Bool := addYears created 3 ≤ keptUntil

/-- Source: Lei 98/2015 [anexo] art. 69 n.º 4 (vigor 2021-07-28). Breach of n.º 1 or 2 is very serious; and
Source: Lei 98/2015 [anexo] art. 69 n.º 5 (vigor 2021-07-28): breach of n.º 3 is serious. -/
def art69Gravity : Duty → Option Gravity
  | .art69n1 | .art69n2 => some .muitoGrave
  | .art69n3 => some .grave
  | _ => none

/-- Source: Lei 98/2015 [anexo] art. 69 n.º 2 (vigor 2021-07-28). Melting is lawful on a date only if both 20-day
clocks (notice, and delivery of lists) have run: it is the later of the two dates. -/
theorem art69_melting_needs_both_clocks (notice listDelivery d : Date) :
    (art69n1Compliant notice d true true true true = true ∧ art69n2MayMelt listDelivery d = true) ↔
      (notice.addDays 20 ≤ d ∧ listDelivery.addDays 20 ≤ d) := by
  simp [art69n1Compliant, art69n2MayMelt, art66n6MayAlterOrSell]

/-- The notice of n.º 1 does not make melting lawful under n.º 2: notice on 1 Jan, lists delivered on 10 Jan,
melting planned for 21 Jan satisfies n.º 1 but not n.º 2. -/
theorem art69_notice_does_not_imply_wait :
    art69n1Compliant ⟨2020, 1, 1⟩ ⟨2020, 1, 21⟩ true true true true = true ∧
    art69n2MayMelt ⟨2020, 1, 10⟩ ⟨2020, 1, 21⟩ = false := by decide

/-! ### Article 74 -/

/-- Source: Lei 98/2015 [anexo] art. 74 n.º 1 (vigor 2017-11-01). Articles in free circulation for own consumption of
natural or legal persons are subject to examination by the Contrastaria. -/
def art74n1SubjectToExamination (inFreeCirculation ownConsumption : Bool) : Bool := inFreeCirculation && ownConsumption

/-- Source: Lei 98/2015 [anexo] art. 74 n.º 2 (vigor 2017-11-01). Articles that do not meet the legal conditions are
returned without marking, after payment of the fees. -/
def art74n2ReturnedWithoutMarking (meetsLegalConditions feesPaid : Bool) : Bool := !meetsLegalConditions && feesPaid

/-- Source: Lei 98/2015 [anexo] art. 74 n.º 3 (vigor 2017-11-01). Importing up to 10 articles a year is presumed own
consumption, unless a justified reason is shown. -/
def art74n3PresumedOwnConsumption (articlesImportedInYear : Nat) (justifiedReason : Bool) : Bool :=
  articlesImportedInYear ≤ 10 && !justifiedReason

/-- The presumption is monotone in the number of articles and the 11th article already falls outside it. -/
theorem art74n3_monotone (n m : Nat) (j : Bool) (h : n ≤ m)
    (hm : art74n3PresumedOwnConsumption m j = true) : art74n3PresumedOwnConsumption n j = true := by
  simp only [art74n3PresumedOwnConsumption, Bool.and_eq_true, decide_eq_true_eq] at hm ⊢
  exact ⟨by omega, hm.2⟩

theorem art74n3_eleventh_not_presumed (j : Bool) : art74n3PresumedOwnConsumption 11 j = false := by
  simp [art74n3PresumedOwnConsumption]

/-! ### Article 92 -/

/-- A crime of the Penal Code (`number`, `hasLetterA` for "-A") or of Lei 36/94. -/
inductive Crime where
  | penalCode (number : Nat) (hasLetterA : Bool)
  | lei36_94
  deriving DecidableEq, Repr

/-- Source: Lei 98/2015 [anexo] art. 92 n.º 1 (vigor 1900-01-01). Crimes listed: CP 203, 204, 205, 209 to 214, 227,
227-A, 231, 232, 234, 235, and Lei 36/94. -/
def art92n1Listed : Crime → Bool
  | .lei36_94 => true
  | .penalCode n false => [203, 204, 205, 209, 210, 211, 212, 213, 214, 227, 231, 232, 234, 235].contains n
  | .penalCode n true => n == 227

/-- Source: Lei 98/2015 [anexo] art. 92 n.º 1 (vigor 1900-01-01). The accessory penalty of ban from the activity may be
imposed on a person convicted of a listed crime that involved precious metal and was committed in the exercise of a
profession or professional activity; its length is 2 to 10 years (24 to 120 months). -/
def art92n1Available (c : Crime) (preciousMetalInvolved committedInProfession : Bool) : Bool :=
  art92n1Listed c && preciousMetalInvolved && committedInProfession

/-- Source: Lei 98/2015 [anexo] art. 92 n.º 1 (vigor 1900-01-01). Length of the ban in months: between 2 and 10 years. -/
def art92n1LengthValid (months : Nat) : Bool := 24 ≤ months && months ≤ 120

/-- Penalty for breach of a ban. -/
inductive BanBreachPenalty where
  | art353PenalCode
  | graverPenaltyUnderOtherProvision
  deriving DecidableEq, Repr

/-- Source: Lei 98/2015 [anexo] art. 92 n.º 2 (vigor 1900-01-01). Whoever carries on the activity, personally or through
an intermediary, during the ban is punished under art. 353 of the Penal Code, unless another provision gives a graver
penalty. -/
def art92n2Penalty (exercisesDuringBan : Bool) (graverPenaltyElsewhere : Bool) : Option BanBreachPenalty :=
  if exercisesDuringBan then
    some (if graverPenaltyElsewhere then .graverPenaltyUnderOtherProvision else .art353PenalCode)
  else none

example : art92n1Listed (.penalCode 227 true) = true := by decide
example : art92n1Listed (.penalCode 206 false) = false := by decide

/-! ### Article 93 -/

/-- Source: Lei 98/2015 [anexo] art. 93 n.º 1 (vigor 2021-07-28). Only ASAE may, urgently and without hearing the
interested parties, suspend the activity and provisionally close the premises, and only when there is a serious and
imminent risk to persons' safety. -/
def art93n1MayOrderSuspension (who : Authority) (seriousRisk imminentRisk : Bool) : Bool :=
  who == .asae && seriousRisk && imminentRisk

/-- Source: Lei 98/2015 [anexo] art. 93 n.º 2 (vigor 2021-07-28). Police and ASAE may immediately close the premises
temporarily on strong indications of money laundering, handling stolen goods, robbery or theft, or in flagrante
delicto. -/
def art93n2MayOrderClosure (who : Authority) (strongIndiciaOfListedCrime flagranteDelicto : Bool) : Bool :=
  (who == .police || who == .pj || who == .asae) && (strongIndiciaOfListedCrime || flagranteDelicto)

/-- Source: Lei 98/2015 [anexo] art. 93 n.º 3 (vigor 2021-07-28). A closure under n.º 2 is reported to the Ministério
Público at the latest 72 hours after the facts. -/
def art93n3ReportOnTime (hoursAfterFacts : Nat) : Bool := hoursAfterFacts ≤ 72

/-- Source: Lei 98/2015 [anexo] art. 93 n.º 3 (vigor 2021-07-28). The INCM and ASAE are informed; ASAE need not be if
it ordered the measure itself. -/
def art93n3Informed (orderedBy : Authority) : List Authority :=
  if orderedBy == .asae then [.ministerioPublico, .incm] else [.ministerioPublico, .incm, .asae]

/-- Defects of a precious-metal article found on the market (art. 93 n.º 4 a) to f)). -/
structure MarketDefects where
  noContrastariaMark : Bool
  noFinenessMarkWhenContrastariaMarkLacksIt : Bool
  noResponsibilityMark : Bool
  falseOrAbusedContrastariaMark : Bool
  unrecognisedForeignContrastariaMark : Bool
  undepositedForeignResponsibilityMark : Bool

/-- Source: Lei 98/2015 [anexo] art. 93 n.º 4 (vigor 2021-07-28). ASAE or INCM may immediately withdraw an article from
the market when any of the defects a) to f) is found, unless the RJOC exempts it. -/
def art93n4MayWithdraw (who : Authority) (exemptedByRJOC : Bool) (d : MarketDefects) : Bool :=
  (who == .asae || who == .incm) && !exemptedByRJOC &&
    (d.noContrastariaMark || d.noFinenessMarkWhenContrastariaMarkLacksIt || d.noResponsibilityMark ||
     d.falseOrAbusedContrastariaMark || d.unrecognisedForeignContrastariaMark || d.undepositedForeignResponsibilityMark)

/-- Source: Lei 98/2015 [anexo] art. 93 n.º 5 (vigor 2021-07-28). A precautionary measure lasts while its grounds
persist and until the final decision in the offence proceeding. -/
def art93n5InForce (groundsPersist finalDecisionTaken : Bool) : Bool := groundsPersist && !finalDecisionTaken

/-- Under n.º 1 the police cannot suspend the activity; only ASAE can. -/
theorem art93n1_only_asae (who : Authority) (a b : Bool) :
    art93n1MayOrderSuspension who a b = true → who = .asae := by
  cases who <;> simp [art93n1MayOrderSuspension]

/-! ### Article 94 -/

/-- Source: Lei 98/2015 [anexo] art. 94 n.º 1 (vigor 2017-11-01). Seized articles may be deposited at the
Contrastarias, only for expert examination, when the competent authorities request it. -/
def art94n1MayDeposit (seized requestedByCompetentAuthority purposeOnlyExpertExamination : Bool) : Bool :=
  seized && requestedByCompetentAuthority && purposeOnlyExpertExamination

/-- Source: Lei 98/2015 [anexo] art. 94 n.º 2 (vigor 2017-11-01). After the examination the authorities are notified
and must collect the article within 10 days: the last day is `notification + 10`. -/
def art94n2CollectedOnTime (notified collected : Date) : Bool := collected ≤ notified.addDays 10

/-! ### Article 95 -/

/-- Source: Lei 98/2015 [anexo] art. 95 n.º 5 (vigor 2021-07-28). The PJ investigates breaches of art. 66 n.ºs 5, 6
and 8 and of art. 69 n.ºs 1 and 2. -/
def art95n5PJInvestigates : Duty → Bool
  | .art66n5 | .art66n6 | .art66n8 | .art69n1 | .art69n2 => true
  | _ => false

/-- Source: Lei 98/2015 [anexo] art. 95 n.º 9 (vigor 2021-07-28). The national director of the PJ decides on breaches of
art. 66 n.ºs 5 and 6 and of art. 69 n.ºs 1 and 2 (note: not n.º 8). -/
def art95n9PJDirectorDecides : Duty → Bool
  | .art66n5 | .art66n6 | .art69n1 | .art69n2 => true
  | _ => false

/-- Source: Lei 98/2015 [anexo] art. 95 n.º 8 (vigor 2021-07-28). Subject to n.º 9, the decision is for the director of
the Contrastaria, the inspector-general of ASAE or the director-general of the AT, for the processes their entity
investigated. The PJ is not among them. -/
def art95n8DecidesOwnProcess : Authority → Bool
  | .contrastaria | .asae | .at => true
  | _ => false

/-- Source: Lei 98/2015 [anexo] art. 95 n.º 7 (vigor 2021-07-28). Not providing, or providing inexact or incomplete,
information requested by the Contrastaria or the supervisory authorities is a serious economic offence. -/
def art95n7Offence (notProvided inexactOrIncomplete : Bool) : Option Gravity :=
  if notProvided || inexactOrIncomplete then some .grave else none

/-- Observation: for a breach of art. 66 n.º 8 the PJ investigates (n.º 5) but neither n.º 9 (which omits n.º 8) nor n.º 8
(which does not list the PJ) names who decides. Whether another rule (RJCE) fills the gap is outside this act. -/
theorem art95_pj_instructs_but_nobody_decides_art66n8 :
    art95n5PJInvestigates .art66n8 = true ∧ art95n9PJDirectorDecides .art66n8 = false ∧
      art95n8DecidesOwnProcess .pj = false := by decide

/-! ### Article 97 -/

/-- Accessory sanctions of art. 97 n.º 1; durations in months. -/
inductive Sanction where
  | forfeiture
  | banFromActivity (months : Nat)
  | closure (months : Nat)
  | licenceSuspension (months : Nat)
  | lossOfSubsidies
  | destruction
  deriving DecidableEq, Repr

/-- Source: Lei 98/2015 [anexo] art. 97 n.º 1 (vigor 2017-11-01). Accessory sanctions may be applied together with the
coima only for serious and very serious offences, with the limits: ban 2 to 10 years, closure up to 2 years, licence
suspension up to 5 years. -/
def art97n1Valid (g : Gravity) (s : Sanction) : Bool :=
  g != .leve &&
  match s with
  | .banFromActivity m => 24 ≤ m && m ≤ 120
  | .closure m => 0 < m && m ≤ 24
  | .licenceSuspension m => 0 < m && m ≤ 60
  | _ => true

/-- Source: Lei 98/2015 [anexo] art. 97 n.º 3 (vigor 2017-11-01). ASAE and INCM may suspend the licence of an appraiser
or assayer-smelter who was finally convicted of a crime related to the activity, or who has repeatedly and seriously
breached the regime. -/
def art97n3MaySuspendLicence (who : Authority) (convictedFinally repeatedGraveBreach : Bool) : Bool :=
  (who == .asae || who == .incm) && (convictedFinally || repeatedGraveBreach)

/-- Source: Lei 98/2015 [anexo] art. 97 n.º 4 (vigor 2017-11-01). ASAE, after hearing INCM, may suspend an appraiser's
professional title for proven errors in valuations more than twice (three or more). -/
def art97n4MaySuspendTitle (who : Authority) (incmHeard : Bool) (provenErroneousValuations : Nat) : Bool :=
  who == .asae && incmHeard && 2 < provenErroneousValuations

/-- Source: Lei 98/2015 [anexo] art. 97 n.º 5 (vigor 2017-11-01). Publication of the sentence extract may be imposed by
ASAE or INCM; for an establishment open to the public the extract must be posted for 30 days. -/
def art97n5PostingValid (openToPublic : Bool) (daysPosted : Nat) : Bool := openToPublic && daysPosted == 30

/-- Source: Lei 98/2015 [anexo] art. 97 n.º 6 (vigor 2017-11-01). The sanctions of n.º 1 b), c) and d) are publicised at
the offender's expense. -/
def art97n6Publicised : Sanction → Bool
  | .banFromActivity _ | .closure _ | .licenceSuspension _ => true
  | _ => false

/-- A slight offence admits no accessory sanction. -/
theorem art97_none_for_leve (s : Sanction) : art97n1Valid .leve s = false := by
  simp [art97n1Valid]

/-- The court's ban of art. 92 n.º 1 and the administrative ban of art. 97 n.º 1 b) have the same limits (2 to 10
years), so a very serious offence and a crime allow the same range. -/
theorem art92_art97b_same_range (m : Nat) :
    art92n1LengthValid m = art97n1Valid .muitoGrave (.banFromActivity m) := by
  simp [art92n1LengthValid, art97n1Valid]

/-! ### Article 101 -/

/-- Source: Lei 98/2015 [anexo] art. 101 n.º 1 (vigor 1900-01-01). An article not withdrawn from the Contrastaria
within one year from presentation (or from notification of the decision allowing collection, if any) is lost to the
State. `date` is the day considered. -/
def art101n1LostToState (presented : Date) (notified : Option Date) (date : Date) : Bool :=
  addYears (notified.getD presented) 1 < date

/-- Source: Lei 98/2015 [anexo] art. 101 n.º 2 (vigor 1900-01-01). Articles lost are sold by public auction announced by
posters; copies are sent to the goldsmiths' representative bodies at least 10 days before the sale. -/
def art101n2NoticeOnTime (copiesSent sale : Date) : Bool := copiesSent.addDays 10 ≤ sale

/-- On the anniversary itself the article is still not lost. -/
theorem art101_not_lost_on_anniversary (p : Date) : art101n1LostToState p none (addYears p 1) = false := by
  simp [art101n1LostToState, Option.getD]
  show ¬ (addYears p 1).key < (addYears p 1).key
  omega

/-! ### Articles 106 and 108 -/

/-- Source: Lei 98/2015 [anexo] art. 106 n.º 2 (vigor 2017-11-01). The annual report is presented by 31 March of the
year after the one it concerns. -/
def art106n2OnTime (reportYear : Nat) (presented : Date) : Bool := presented ≤ ⟨reportYear + 1, 3, 31⟩

/-- The first business day strictly after `d`, looking at most `fuel` days ahead. -/
def nextBusinessDay (isBusinessDay : Date → Bool) (d : Date) : Nat → Date
  | 0 => d.addDays 1
  | f + 1 =>
    let n := d.addDays 1
    if isBusinessDay n then n else nextBusinessDay isBusinessDay n f

/-- `k` business days after `d`. -/
def addBusinessDays (isBusinessDay : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | k + 1 => addBusinessDays isBusinessDay (nextBusinessDay isBusinessDay d 366) k

/-- Source: Lei 98/2015 [anexo] art. 108 n.º 2 (vigor 2017-11-01). Without a special provision, the default period to
act is 20 working days, counted from `start`; the last day is returned. -/
def art108n2DefaultDeadline (isBusinessDay : Date → Bool) (hasSpecialProvision : Bool) (start : Date) : Option Date :=
  if hasSpecialProvision then none else some (addBusinessDays isBusinessDay start 20)

/-- Monday-to-Friday calendar (no holidays). -/
def weekdaysOnly (d : Date) : Bool := d.weekday < 5

/-- Twenty working days from Wednesday 2026-12-09 end on Wednesday 2027-01-06 (28 calendar days). -/
example : art108n2DefaultDeadline weekdaysOnly false ⟨2026, 12, 9⟩ = some ⟨2027, 1, 6⟩ := by decide +kernel

end Law.Acts.Lei_98_2015.P002
