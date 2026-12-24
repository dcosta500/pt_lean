import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Counting

/-!
# DL 47344/1966: transitional rules of the approving decree; Código Civil, articles 144 to 720

## Articles formalized
* Approving decree [decreto]: 9 (universal and family partnerships), 13 (annulment of marriage),
  14 (effects of marriage), 15 (property regime), 16 (gifts, separation, divorce), 18 (denial of
  paternity), 19 (actions to establish filiation), 21 (guardianship); and 2, on which they rest
  (entry into force and pending actions).
* Código Civil [anexo]: 144, 155 (maior acompanhado), 174 (call of the general meeting), 192
  (extinction of foundations), 228 (life of an offer), 416 (pre-emption), 453 with 455 (contrato
  para pessoa a nomear), 482 (prescription of unjust enrichment), 560 (compound interest), 618
  (impugnação pauliana), 648, 652, 654 (fiança), 659 (consignação de rendimentos), 693 and 720
  (hipoteca).

## Modelling choices and readings
* Periods in months and years end on the corresponding day (`GeralObrigacoes.addMonths`, CC 279.º c));
  periods in days exclude the day of the event, and "oito dias" is one week (`Law.Prazos.ccEnd`,
  CC 279.º b), d)). Both move to the next open day when they end on a Sunday or holiday, or, for acts
  to be done in court, also in the judicial holidays (279.º e)). `C` is the calendar. These rules apply
  to statutory periods through CC 296.º. A period "has elapsed" from the day after its last day.
* 482: the end of the prescription is not moved, as in CC 730 (`P002`): nobody has to do an act on
  the last day. The letter of 279.º e) and 296.º supports the other reading, in which it is moved.
* The decree's dates are written "até 31 de Maio de 1967"; the Code entered into force on the next day.
* The decree refers to the Code as published in 1966. Several of the provisions it names were later
  rewritten or repealed (1739.º, 1817.º, 1818.º, 1820.º, 1854.º), and the database holds only the
  present text, so what they say is an input and is not read from today's articles.
* Decree 13 n.º 2: the periods of CC 297.º are in days, through `GeralObrigacoes.end297`; a period
  already over on 1 June 1967 is not reopened, since 297.º speaks of periods "em curso". There is no
  calendar in `annulmentLastDay`: its end is the nominal one, and to sue it still passes from a
  Sunday, a holiday or the judicial holidays (279.º e)).
* Decree 19, "desde que não tenha caducado antes": main reading, before the Code entered into force
  (`mayInvestigateFiliation`); alternative, before the action is brought
  (`mayInvestigateFiliationB`). `filiation_readings_differ_iff` gives the exact cases.
* 174 n.º 1: eight days between dispatch and meeting (`sent + 8 ≤ meeting`). N.º 2 is read as dispensing
  with the postal dispatch only: the advance and the contents of the notice stay.
* 192 n.º 2 c): for a foundation that never acted, the three years run from its recognition.
* 228: alínea b) is taken to prevail over c) when an immediate reply is asked of an absent person
  (`immediate_reply_also_meets_c`). An oral offer to a person present, with no period and no request
  for an immediate reply, is not covered by the article (`none`).
* 416 n.º 2: if the holder is bound to a shorter period and the obligor still grants a longer one, the
  grant prevails.
* 648 e): the five years are counted from the assumption of the fiança (the text names no start), and
  the second limb (legal extension of an obligation with a term) does not need five years.
* 652 n.º 2 threatens lapse "sob igual cominação" but sets no period of its own, and the two months
  of n.º 1 run from a maturity that does not exist yet: the creditor's last day is an input.
* 659 n.º 2: an agreed period above fifteen years is cut down to fifteen.
* 693 n.º 2: interest is constant over time and measured in months; amounts are in twelfths of a cent.

## Findings
None. Observations: `origination_clause_never_enough` (560), `month_floor_idle_if_notified_early` (652), `consignment_on_land_always_ends` (659),
`reduction_grounds_differ_in_cover` and `better_cover_without_ground` (720),
`clash_only_on_first_day` (decree 2 and 13).

## Left out
* Suspension and interruption of prescription (482), and the effects of capitalisation beyond the base.
* The discretion of the recognising authority and of the court ("podem ser extintas").
* 416 n.º 1: whether the communication is complete is an input.
-/

namespace Law.Acts.DL_47344_1966.P001
open Law Law.Date
open Law.Civil.GeralObrigacoes (addMonths addYears WF addMonths_mono addMonths_chain_le
  addMonths_strict le_trans' end297 dmax dmin)
open Law.Prazos (Cal ccEnd ccOpen ccJuizoOpen roll)

/-! ## Shared helpers -/

/-- Last day, as a day number, of a period whose nominal last day is `e`: moved to the next open day. `emJuizo`: the act has to be done in court, so judicial holidays count as closed. -/
def closing (C : Cal) (emJuizo : Bool) (e : Date) : Nat :=
  roll (if emJuizo then ccJuizoOpen C else ccOpen C) (toDays e)

/-- `k` years counted from `s` have elapsed on `t`: `t` is after the last day of the period. -/
def yearsElapsed (s : Date) (k : Nat) (t : Date) : Bool := decide (addYears s k < t)

/-! ## Decree: entry into force and pending actions -/

/-- "até 31 de Maio de 1967": the last day of the old law. -/
def cutoff : Date := ⟨1967, 5, 31⟩

/-- Source: DL 47344/1966 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Day on which article `a` of the Code enters into force: 1 June 1967, but 1 January 1968 for 1841.º to 1850.º. -/
def entryIntoForce (a : Nat) : Date :=
  if 1841 ≤ a ∧ a ≤ 1850 then ⟨1968, 1, 1⟩ else ⟨1967, 6, 1⟩

/-- First day of the Code in general. -/
def entry : Date := ⟨1967, 6, 1⟩

/-- Source: DL 47344/1966 [decreto] art. 2 n.º 2 (vigor 1900-01-01). The Code does not apply to an action pending in court on the day it enters into force, except as the decree provides in its articles 17.º and 21.º (`excepted`). -/
def codeReachesAction (pendingOnEntryDay excepted : Bool) : Bool := !pendingOnEntryDay || excepted

/-! ## Decree 9: universal and family partnerships -/

inductive Sociedade | universal | familiar | outra
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [decreto] art. 9 (vigor 1900-01-01). First and last articles of the Código Civil of 1867 that govern the partnership on day `t`: only if it was formed by 31 May 1967, and until its extinction (`extinct`, `none` while it lasts). `none` = the article does not apply. -/
def oldCodeRules (k : Sociedade) (formed : Date) (extinct : Option Date) (t : Date) :
    Option (Nat × Nat) :=
  let alive := match extinct with
    | none => true
    | some e => decide (t ≤ e)
  if formed ≤ cutoff ∧ formed ≤ t ∧ alive = true then
    match k with
    | .universal => some (1243, 1248)
    | .familiar => some (1281, 1297)
    | .outra => none
  else none

/-! ## Decree 13: annulment of marriage -/

/-- Source: DL 47344/1966 [decreto] art. 13 n.º 1 (vigor 1900-01-01). The article bars a declaration of nullity or annulment: a civil marriage celebrated by 31 May 1967, a ground not recognised by both the old and the new law, and no action on it already pending on that date. -/
def annulmentBarred (civil : Bool) (celebrated : Date) (groundOld groundNew pendingAtCutoff : Bool) :
    Bool :=
  civil && decide (celebrated ≤ cutoff) && !(groundOld && groundNew) && !pendingAtCutoff

/-- Source: DL 47344/1966 [decreto] art. 13 n.º 2 (vigor 1900-01-01). CC 1639.º to 1646.º (who may sue, and when) govern the actions brought after 31 May 1967. -/
def newAnnulmentRulesApply (filed : Date) : Bool := decide (cutoff < filed)

/-- Source: DL 47344/1966 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Last day (day number) to bring such an action, "sem prejuízo do que, relativamente aos prazos, prescreve o artigo 297.º". `s` = day the period starts; `oldP`, `newP` = its length in days in the old law and in the Code. A period starting under the Code has the new length; one already over stays over; one still running follows CC 297.º. -/
def annulmentLastDay (s oldP newP : Nat) : Nat :=
  if toDays entry ≤ s then s + newP
  else if s + oldP < toDays entry then s + oldP
  else end297 s oldP (toDays entry) newP

/-- A period still running on 1 June 1967 is never closed on the spot by a shorter new period: at least
that day remains, whatever the two lengths. -/
theorem running_period_not_cut_off (s oldP newP : Nat) (hs : s < toDays entry)
    (hrun : toDays entry ≤ s + oldP) : toDays entry ≤ annulmentLastDay s oldP newP := by
  unfold annulmentLastDay end297 Law.Civil.GeralObrigacoes.endShorter
    Law.Civil.GeralObrigacoes.endLonger
  split
  · omega
  · split
    · omega
    · split <;> omega

/-- If "pendentes … no dia da sua entrada em vigor" (decree 2.º n.º 2) covers an action filed on that
very day, that rule excludes the Code and 13.º n.º 2 applies it for exactly one filing date, 1 June 1967.
Reading "pendentes" as already filed when the day began removes the clash. -/
theorem clash_only_on_first_day (filed : Date) :
    (codeReachesAction (decide (filed ≤ entry)) false = false ∧ newAnnulmentRulesApply filed = true) ↔
      19670531 < filed.key ∧ filed.key ≤ 19670601 := by
  simp only [codeReachesAction, newAnnulmentRulesApply, Bool.or_false, Bool.not_eq_false',
    decide_eq_true_eq]
  show (filed.key ≤ 19670601 ∧ 19670531 < filed.key) ↔ _
  exact And.comm

/-! ## Decree 14 to 16: effects of marriage, property regime, gifts, separation and divorce -/

/-- Source: DL 47344/1966 [decreto] art. 14 (vigor 1900-01-01). On day `t`, CC 1671.º to 1697.º (`a` = article number) govern a marriage celebrated by 31 May 1967. -/
def newEffectsGovernOldMarriage (a : Nat) (celebrated t : Date) : Bool :=
  decide (1671 ≤ a ∧ a ≤ 1697 ∧ celebrated ≤ cutoff ∧ entry ≤ t)

/-- Source: DL 47344/1966 [decreto] art. 14 (vigor 1900-01-01). An act done by the spouses of such a marriage while the old law was in force is in no case annulled if it was not defective under that law. -/
def spousesActProtected (celebrated actDate : Date) (defectiveUnderOldLaw : Bool) : Bool :=
  decide (celebrated ≤ cutoff ∧ actDate ≤ cutoff) && !defectiveUnderOldLaw

/-- Source: DL 47344/1966 [decreto] art. 15 (vigor 1900-01-01). Does article `a` n.º `n` of the Code, within 1717.º to 1752.º, apply to a marriage celebrated by 31 May 1967? Only so far as it is held to interpret the earlier law, except 1739.º n.º 2, which applies regardless. -/
def propertyRuleAppliesToOldMarriage (a n : Nat) (celebrated : Date) (interpretative : Bool) : Bool :=
  decide (1717 ≤ a ∧ a ≤ 1752 ∧ celebrated ≤ cutoff) &&
    (interpretative || decide (a = 1739 ∧ n = 2))

/-- The matters listed in decree 16.º n.º 1, and any other. -/
inductive Matter
  | caducidadeDoacoesParaCasamento | doacoesEntreCasados | separacaoConjugesOuBens | divorcio | outra
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [decreto] art. 16 n.º 1 (vigor 1900-01-01). The Code's rules on the listed matters apply to marriages celebrated by 31 May 1967, save in actions pending on the day the Code enters into force. -/
def newRulesOnMatter (m : Matter) (celebrated : Date) (inPendingAction : Bool) : Bool :=
  decide (m ≠ .outra ∧ celebrated ≤ cutoff) && codeReachesAction inPendingAction false

/-- Source: DL 47344/1966 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Judicial separation of persons and property, or divorce, of spouses married by 31 May 1967 cannot be decreed on a fact that was not relevant under the law in force when it happened. `relevantUnderLawOf d` = the law in force on day `d` treats the fact as a ground. -/
def decreeBarred (celebrated factDate : Date) (relevantUnderLawOf : Date → Bool) : Bool :=
  decide (celebrated ≤ cutoff) && !relevantUnderLawOf factDate

/-! ## Decree 18 and 19: filiation -/

/-- Last day of the special period of decree 18.º. -/
def denialLastDay : Date := ⟨1967, 10, 31⟩

/-- Source: DL 47344/1966 [decreto] art. 18 n.º 1 (vigor 1900-01-01). The mother's husband may bring the action on this special footing: filed by 31 October 1967, child born before the Code entered into force, on a fact of alínea c) or d) of CC 1817.º (1966 text). It holds notwithstanding CC 1818.º, so the period of that article is not a condition. -/
def husbandMayDeny (filed born : Date) (groundC groundD : Bool) : Bool :=
  decide (filed ≤ denialLastDay ∧ born < entry) && (groundC || groundD)

/-- Source: DL 47344/1966 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The juvenile court receives the request of CC 1820.º (1966 text) within the same period, if the child is under fourteen on the day it is presented. -/
def officialDenialRequestReceived (presented born : Date) : Bool :=
  decide (presented ≤ denialLastDay ∧ presented < addYears born 14)

/-- Last day of the special period of decree 19.º. -/
def filiationLastDay : Date := ⟨1968, 5, 31⟩

/-- Source: DL 47344/1966 [decreto] art. 19 (vigor 1900-01-01). May an action to establish illegitimate maternity or paternity be brought on `filed`, as regards the period of CC 1854.º n.º 1 (1966 text)? Yes if that period is not used up; if it is, still until 31 May 1968, unless the right had lapsed under the earlier law (`oldLastDay` = its last day there) before the Code entered into force. -/
def mayInvestigateFiliation (codePeriodOver : Bool) (oldLastDay filed : Date) : Bool :=
  !codePeriodOver || decide (filed ≤ filiationLastDay ∧ ¬ oldLastDay < entry)

/-- Source: DL 47344/1966 [decreto] art. 19 (vigor 1900-01-01). Alternative reading of "desde que não tenha caducado antes": the right must not have lapsed under the earlier law before the action is brought. -/
def mayInvestigateFiliationB (codePeriodOver : Bool) (oldLastDay filed : Date) : Bool :=
  !codePeriodOver || decide (filed ≤ filiationLastDay ∧ ¬ oldLastDay < filed)

/-- For actions brought under the Code, the two readings of "antes" differ exactly when the Code's
period is over and the old one ended between 1 June 1967 and the day before filing: only the main
reading lets the action in. -/
theorem filiation_readings_differ_iff (over : Bool) (oldLast filed : Date) (h : entry ≤ filed) :
    mayInvestigateFiliation over oldLast filed ≠ mayInvestigateFiliationB over oldLast filed ↔
      over = true ∧ filed ≤ filiationLastDay ∧ entry ≤ oldLast ∧ oldLast < filed := by
  have h' : entry.key ≤ filed.key := h
  cases over
  · simp [mayInvestigateFiliation, mayInvestigateFiliationB]
  · simp only [mayInvestigateFiliation, mayInvestigateFiliationB, Bool.not_true, Bool.false_or,
      true_and, ne_eq, decide_eq_decide]
    show ¬((filed.key ≤ filiationLastDay.key ∧ ¬ oldLast.key < entry.key) ↔
      (filed.key ≤ filiationLastDay.key ∧ ¬ oldLast.key < filed.key)) ↔
      (filed.key ≤ filiationLastDay.key ∧ entry.key ≤ oldLast.key ∧ oldLast.key < filed.key)
    omega

/-! ## Decree 21: guardianship -/

/-- Source: DL 47344/1966 [decreto] art. 21 (vigor 1900-01-01). The Code's rules on tutela and curatela govern those set up by 31 May 1967 too. -/
def newGuardianshipRules (setUp : Date) : Bool := decide (setUp ≤ cutoff)

/-- Source: DL 47344/1966 [decreto] art. 21 (vigor 1900-01-01). A tutor or curator already appointed in one of them keeps the office until excused, removed or exonerated; the change of law alone does not end it. -/
def guardianKeepsOffice (setUp appointed : Date) (excused removed exonerated : Bool) : Bool :=
  decide (setUp ≤ cutoff ∧ appointed ≤ cutoff) && !(excused || removed || exonerated)

/-! ## CC 144 and 155: maior acompanhado -/

/-- The acompanhante's tie to the person assisted. `outro` includes the unido de facto. -/
inductive Acompanhante | conjuge | descendente | ascendente | outro
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 144 n.ºs 1, 3 (vigor 2019-02-10). Spouse, descendants and ascendants cannot be excused; any other acompanhante may ask, on a ground of CC 1934.º (`ground1934`). -/
def mayBeExcused (k : Acompanhante) (ground1934 : Bool) : Bool :=
  match k with
  | .outro => ground1934
  | _ => false

/-- Source: DL 47344/1966 [anexo] art. 144 n.ºs 1–3 (vigor 2019-02-10). May the acompanhante leave at his own request after serving since `since`? Spouse and ascendants never; a descendant after five years if there are other descendants equally suitable; anyone else after five years (replacement). -/
def mayLeaveOnRequest (k : Acompanhante) (since t : Date) (ownRequest otherSuitableDescendants : Bool) :
    Bool :=
  ownRequest && yearsElapsed since 5 t &&
    match k with
    | .conjuge | .ascendente => false
    | .descendente => otherSuitableDescendants
    | .outro => true

/-- Source: DL 47344/1966 [anexo] art. 155 (vigor 1900-01-01). Last day for the court's next review of the measures: the interval set in the judgment (`sentenceMonths`, `none` if it sets none), and never more than five years after the judgment or the last review. -/
def nextReviewBy (last : Date) (sentenceMonths : Option Nat) : Date :=
  addMonths last (min (sentenceMonths.getD 60) 60)

/-! ## CC 174: call of the general meeting of an association -/

structure Call where
  /-- Day of dispatch of the notice, or of its publication. -/
  sent : Date
  meeting : Date
  /-- A postal notice was dispatched to each associate. -/
  postedToEach : Bool
  /-- The statutes provide for a call by publication. -/
  statutesAllowPublication : Bool
  /-- The notice was published in the manner the law provides for acts of commercial companies. -/
  published : Bool
  /-- The notice states day, hour and place, and the agenda. -/
  contentsComplete : Bool

/-- Source: DL 47344/1966 [anexo] art. 174 n.ºs 1–2 (vigor 2007-10-31). The call is regular: at least eight days ahead, with the required contents, by post to every associate, or by publication where the statutes provide for it. -/
def callRegular (c : Call) : Bool :=
  (c.postedToEach || (c.statutesAllowPublication && c.published)) && c.contentsComplete &&
    decide (toDays c.sent + 8 ≤ toDays c.meeting)

/-- Source: DL 47344/1966 [anexo] art. 174 n.º 4 (vigor 2007-10-31). The presence of all associates cures any irregularity of the call, if none of them opposes holding the meeting. -/
def callDefectRemains (c : Call) (allPresent someoneOpposesMeeting : Bool) : Bool :=
  !callRegular c && !(allPresent && !someoneOpposesMeeting)

/-- Source: DL 47344/1966 [anexo] art. 174 n.º 3 (vigor 2007-10-31). A resolution on a matter outside the agenda is voidable, unless all associates attended and all agreed to add it. -/
def voidableOffAgenda (onAgenda allPresent allAgreedToAdd : Bool) : Bool :=
  !onAgenda && !(allPresent && allAgreedToAdd)

/-! ## CC 192: extinction of foundations -/

structure Foundation where
  recognised : Date
  /-- Last day of the foundation's term, if it was set up for a limited time. -/
  termEnd : Option Date
  /-- Another cause of extinction provided for in the act of institution has occurred. -/
  otherCauseInAct : Bool
  insolvencyClosed : Bool
  continuityAdmissible : Bool
  purposeExhaustedOrImpossible : Bool
  realPurposeDiffers : Bool
  /-- Last relevant activity, if any. -/
  lastActivity : Option Date
  /-- "sistematicamente prosseguido por meios ilícitos ou imorais". -/
  unlawfulMeans : Bool
  againstPublicOrder : Bool

/-- Source: DL 47344/1966 [anexo] art. 192 n.º 1 (vigor 2012-07-14). Causes that extinguish the foundation: end of its term, another cause provided for in the act of institution, or the closing of insolvency proceedings if it cannot continue. -/
def extinguished (f : Foundation) (t : Date) : Bool :=
  (match f.termEnd with | none => false | some e => decide (e < t)) ||
    f.otherCauseInAct || (f.insolvencyClosed && !f.continuityAdmissible)

/-- Source: DL 47344/1966 [anexo] art. 192 n.º 2 (vigor 2012-07-14). The recognising authority may extinguish it: purpose exhausted or impossible, real purpose other than the one in the act of institution (shown by its activities), or no relevant activity in the three years before. -/
def authorityMayExtinguish (f : Foundation) (t : Date) : Bool :=
  f.purposeExhaustedOrImpossible || f.realPurposeDiffers ||
    yearsElapsed (f.lastActivity.getD f.recognised) 3 t

inductive Claimant | ministerioPublico | entidadeDeReconhecimento | outro
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 192 n.º 3 (vigor 2012-07-14). The court may extinguish it, in an action by the Ministério Público or by the recognising authority only: purpose systematically pursued by unlawful or immoral means, or existence contrary to public order. -/
def courtMayExtinguish (f : Foundation) (by_ : Claimant) : Bool :=
  decide (by_ ≠ .outro) && (f.unlawfulMeans || f.againstPublicOrder)

/-! ## CC 228: how long an offer binds -/

structure Offer where
  /-- Last day of the period for acceptance set by the offeror or agreed, if any. -/
  fixedLastDay : Option Nat
  asksImmediateReply : Bool
  toAbsentPerson : Bool
  inWriting : Bool
  /-- Day by which, in normal conditions, the offer and the acceptance reach their destinations. -/
  normalArrival : Nat

/-- The wording of alínea c): no period set, and an offer to an absent person or in writing. -/
def meetsC (o : Offer) : Bool := o.fixedLastDay.isNone && (o.toAbsentPerson || o.inWriting)

/-- Source: DL 47344/1966 [anexo] art. 228 n.º 1 (vigor 1900-01-01). Last day (day number) on which the offer stands: a) the period set; b) if an immediate reply is asked, the normal arrival of offer and acceptance; c) to an absent person, or in writing to one present, five days after the moment in b). `none`: oral offer to a person present, not covered by the three cases. -/
def offerLastDay (C : Cal) (o : Offer) : Option Nat :=
  match o.fixedLastDay with
  | some d => some d
  | none =>
    if o.asksImmediateReply then some o.normalArrival
    else if o.toAbsentPerson || o.inWriting then some (ccEnd C o.normalArrival 5)
    else none

/-- Source: DL 47344/1966 [anexo] art. 228 n.ºs 1–2 (vigor 1900-01-01). The offer still binds on day `t`: within its duration and not revoked as CC 230.º admits (`validlyRevoked`), which n.º 1 leaves untouched. `none` where n.º 1 gives no duration. -/
def offerBinds (C : Cal) (o : Offer) (validlyRevoked : Bool) (t : Nat) : Option Bool :=
  (offerLastDay C o).map fun e => decide (t ≤ e) && !validlyRevoked

/-- An offer asking an absent person for an immediate reply, with no period set, meets the words of
both b) and c); under b), as applied here, it ends at least five days before c) would have it end. -/
theorem immediate_reply_also_meets_c (C : Cal) (o : Offer) (h : o.fixedLastDay = none)
    (hi : o.asksImmediateReply = true) (ha : o.toAbsentPerson = true) :
    meetsC o = true ∧ offerLastDay C o = some o.normalArrival ∧
      o.normalArrival + 5 ≤ ccEnd C o.normalArrival 5 := by
  refine ⟨by simp [meetsC, h, ha], by simp [offerLastDay, h, hi], ?_⟩
  exact Law.Prazos.ccEnd_ge C o.normalArrival 5

/-! ## CC 416: exercise of a right of pre-emption -/

/-- Source: DL 47344/1966 [anexo] art. 416 n.º 2 (vigor 1900-01-01). Days to exercise the right: eight, or the shorter period the holder is bound to (`boundTo`), or the longer one the obligor grants (`granted`). A `boundTo` that is not shorter and a `granted` that is not longer change nothing. -/
def preemptionDays (boundTo granted : Option Nat) : Nat :=
  let base := min 8 (boundTo.getD 8)
  max base (granted.getD base)

/-- Source: DL 47344/1966 [anexo] art. 416 n.º 2 (vigor 1900-01-01). Last day (day number) to exercise the right, counted from receipt of the communication. -/
def preemptionLastDay (C : Cal) (received : Date) (boundTo granted : Option Nat) : Nat :=
  ccEnd C (toDays received) (preemptionDays boundTo granted)

/-- Source: DL 47344/1966 [anexo] art. 416 n.ºs 1–2 (vigor 1900-01-01). The right has lapsed by day `t`: the obligor communicated the planned sale and the clauses of the contract (`complete`), the holder received it, the period is over and the right was not exercised within it. Without a complete communication the period does not start. -/
def preemptionLapsed (C : Cal) (complete : Bool) (received : Option Date) (boundTo granted : Option Nat)
    (exercised : Option Date) (t : Date) : Bool :=
  match received with
  | none => false
  | some r =>
    let e := preemptionLastDay C r boundTo granted
    complete && decide (e < toDays t) &&
      match exercised with
      | none => true
      | some x => decide (e < toDays x)

/-! ## CC 453 and 455: contrato para pessoa a nomear -/

structure Nomination where
  declared : Date
  inWriting : Bool
  toOtherParty : Bool
  /-- Accompanied by the instrument ratifying the contract. -/
  withRatification : Bool
  /-- Date of the power of attorney that accompanies it, if any. -/
  powerOfAttorney : Option Date

/-- Source: DL 47344/1966 [anexo] art. 453 n.º 1 (vigor 1900-01-01). Last day (day number) to nominate: that of the agreed period (`agreedLastDay`), or else the fifth day after the contract was made. -/
def nominationLastDay (C : Cal) (made : Date) (agreedLastDay : Option Nat) : Nat :=
  agreedLastDay.getD (ccEnd C (toDays made) 5)

/-- Source: DL 47344/1966 [anexo] art. 453 n.ºs 1–2 (vigor 1900-01-01); art. 452 n.º 1 (vigor
1900-01-01). The nomination meets the article: a written declaration to the other party, in time and
not before the contract, which reserves the right to nominate, accompanied by the ratification or by
a power of attorney earlier than the contract (without either it is ineffective). -/
def nominationValid (C : Cal) (made : Date) (agreedLastDay : Option Nat) (n : Nomination) : Bool :=
  n.inWriting && n.toOtherParty && decide (toDays made ≤ toDays n.declared) &&
    decide (toDays n.declared ≤ nominationLastDay C made agreedLastDay) &&
    (n.withRatification || match n.powerOfAttorney with
      | none => false
      | some p => decide (p < made))

/-- Contract of 7 September 2026: nominated on that day it is valid, on the 4th it is not. -/
example :
    let nomeadoEm (d : Date) : Nomination := ⟨d, true, true, true, none⟩
    nominationValid Law.Prazos.pt ⟨2026, 9, 7⟩ none (nomeadoEm ⟨2026, 9, 7⟩) = true ∧
    nominationValid Law.Prazos.pt ⟨2026, 9, 7⟩ none (nomeadoEm ⟨2026, 9, 4⟩) = false := by
  decide +kernel

inductive Bound | nomeado | contraenteOriginario | conformeEstipulacao
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 455 n.ºs 1–2 (vigor 1900-01-01). Who takes the rights and duties of the contract: the person nominated (from the date of the contract) if the nomination is valid; otherwise the original party, unless the parties stipulated otherwise. -/
def whoIsBound (C : Cal) (made : Date) (agreedLastDay : Option Nat) (n : Option Nomination)
    (contraryStipulation : Bool) : Bound :=
  match n with
  | some x =>
    if nominationValid C made agreedLastDay x then .nomeado
    else if contraryStipulation then .conformeEstipulacao else .contraenteOriginario
  | none => if contraryStipulation then .conformeEstipulacao else .contraenteOriginario

/-! ## CC 482: prescription of the claim for unjust enrichment -/

/-- Source: DL 47344/1966 [anexo] art. 482 (vigor 1900-01-01). Nominal last day: three years from the date the creditor knew both his right and the person liable (the later of the two), and in any case the ordinary twenty years from the enrichment. `none` = not yet known. -/
def enrichmentTerm (enriched : Date) (knewRight knewPerson : Option Date) : Date :=
  let ordinary := addYears enriched 20
  match knewRight, knewPerson with
  | some a, some b => dmin (addYears (dmax a b) 3) ordinary
  | _, _ => ordinary

/-- Source: DL 47344/1966 [anexo] arts. 482, 279 c) and 296 (vigor 1900-01-01). The claim is
prescribed on day `t`, after the last day of the term, absent suspension or interruption.

An end on a Sunday or a holiday is not moved: the prescription is a duration, and no act has to be
done on its last day. Other reading: the letter of arts. 279 e) and 296 moves it to the first
working day. -/
def enrichmentPrescribed (enriched : Date) (knewRight knewPerson : Option Date) (t : Date) : Bool :=
  decide (enrichmentTerm enriched knewRight knewPerson < t)

/-- The three years end on Sunday, 10 March 2024: the claim is prescribed on Monday, the 11th. -/
example :
    let conhecimento : Option Date := some ⟨2021, 3, 10⟩
    enrichmentPrescribed ⟨2020, 1, 10⟩ conhecimento conhecimento ⟨2024, 3, 10⟩ = false ∧
    enrichmentPrescribed ⟨2020, 1, 10⟩ conhecimento conhecimento ⟨2024, 3, 11⟩ = true := by
  decide

/-! ## CC 560: interest on interest -/

structure OverdueInterest where
  /-- Day the interest fell due. -/
  due : Date
  /-- The interest corresponds to the period from `start` (first day) to `stop` (first day after the period, exclusive), so a full year runs from 1 January to the next 1 January. -/
  start : Date
  stop : Date
  /-- Date of an agreement to capitalise it, if any. -/
  agreement : Option Date
  /-- Date of the court notice to the debtor to capitalise or pay under pain of capitalisation, if any. -/
  courtNotice : Option Date

/-- Source: DL 47344/1966 [anexo] art. 560 n.º 1 (vigor 1900-01-01). On day `t` there is a title to capitalise: an agreement later than the due date, or the court notice of interest already due, from the day it is served. -/
def hasTitle (i : OverdueInterest) (t : Date) : Bool :=
  (match i.agreement with | none => false | some a => decide (i.due < a ∧ a ≤ t)) ||
    (match i.courtNotice with | none => false | some n => decide (i.due ≤ n ∧ n ≤ t))

/-- Source: DL 47344/1966 [anexo] art. 560 n.ºs 1–3 (vigor 1900-01-01). The overdue interest itself bears interest on day `t`: there is a title (n.º 1) and it corresponds to at least one year (n.º 2); either restriction falls away if contrary to particular rules or usages of commerce (n.º 3). -/
def bearsInterest (i : OverdueInterest) (usageAgainstTitle usageAgainstYear : Bool) (t : Date) : Bool :=
  decide (i.due ≤ t) && (usageAgainstTitle || hasTitle i t) &&
    (usageAgainstYear || decide (addYears i.start 1 ≤ i.stop))

/-- Source: DL 47344/1966 [anexo] art. 560 n.º 1 (vigor 1900-01-01). Sum on which interest runs on day `t`: the capital, plus the overdue interest once capitalised. -/
def interestBase (capital overdue : Cents) (i : OverdueInterest) (usageAgainstTitle usageAgainstYear : Bool)
    (t : Date) : Cents :=
  capital + if bearsInterest i usageAgainstTitle usageAgainstYear t then overdue else 0

/-- A compounding clause agreed when the loan was made (or at any time up to the due date) never makes
the interest bear interest outside commercial usages: without a court notice the base stays the
capital, however long the delay. -/
theorem origination_clause_never_enough (capital overdue : Cents) (i : OverdueInterest) (a t : Date)
    (uy : Bool) (ha : i.agreement = some a) (hle : a ≤ i.due) (hn : i.courtNotice = none) :
    interestBase capital overdue i false uy t = capital := by
  have h : ¬ i.due < a := Nat.not_lt.mpr hle
  simp [interestBase, bearsInterest, hasTitle, ha, hn, h]

/-! ## CC 618: lapse of the impugnação pauliana -/

/-- Source: DL 47344/1966 [anexo] art. 618 (vigor 1900-01-01). Last day (day number) to bring the action: five years from the date of the act, whenever the creditor learned of it. The action is an act in court. -/
def paulianaLastDay (C : Cal) (act : Date) : Nat := closing C true (addYears act 5)

/-- Source: DL 47344/1966 [anexo] art. 618 (vigor 1900-01-01). The right to challenge the act has lapsed, given the day the action was brought (`none` = not brought) and today's date `t`. -/
def paulianaLapsed (C : Cal) (act : Date) (filed : Option Date) (t : Date) : Bool :=
  decide (paulianaLastDay C act < toDays (filed.getD t))

/-! ## CC 648, 652, 654: fiança -/

structure Fianca where
  assumed : Date
  /-- a) The creditor obtained an enforceable judgment against the fiador. -/
  enforceableJudgment : Bool
  /-- b) The risks of the fiança became appreciably greater. -/
  riskAggravated : Bool
  /-- c) After the assumption, the debtor put himself in the situation of CC 640.º b) (cannot be sued or enforced against in the territory). -/
  debtorOutOfReach : Bool
  /-- d) Last day by which the debtor undertook to release the fiador, if any. -/
  releasePromisedBy : Option Date
  /-- d) The event on which the debtor undertook to release the fiador has occurred. -/
  releaseEventOccurred : Bool
  principalHasTerm : Bool
  /-- e) Legal extension of the term imposed on either party. -/
  legalExtension : Bool

/-- Source: DL 47344/1966 [anexo] art. 648 a)–e) (vigor 1900-01-01). On day `t` the fiador may demand his release, or security for his contingent claim against the debtor. Alínea e): five years elapsed if the principal obligation has no term, or a legal extension if it has one. -/
def mayDemandReleaseOrSecurity (f : Fianca) (t : Date) : Bool :=
  f.enforceableJudgment || f.riskAggravated || f.debtorOutOfReach ||
    ((match f.releasePromisedBy with | none => false | some d => decide (d < t)) ||
      f.releaseEventOccurred) ||
    (if f.principalHasTerm then f.legalExtension else yearsElapsed f.assumed 5 t)

/-- Source: DL 47344/1966 [anexo] art. 652 n.º 1 (vigor 1900-01-01). The fiador may demand that the creditor proceed against the debtor: he has the benefício da excussão, and the obligation has a term and has fallen due. -/
def mayDemandAction (excussion hasTerm : Bool) (due demanded : Date) : Bool :=
  excussion && hasTerm && decide (due ≤ demanded)

/-- Source: DL 47344/1966 [anexo] art. 652 n.º 1 (vigor 1900-01-01). Nominal last day for the creditor to proceed: two months from the due date, but not before one month has passed since he was notified. -/
def creditorTerm (due notified : Date) : Date := dmax (addMonths due 2) (addMonths notified 1)

/-- Source: DL 47344/1966 [anexo] art. 652 n.º 1 (vigor 1900-01-01). The fiança lapses: a demand the fiador was entitled to make, and by day `t` the period is over without the creditor having proceeded against the debtor within it. -/
def fiancaLapses (C : Cal) (excussion hasTerm : Bool) (due notified : Date) (proceeded : Option Date)
    (t : Date) : Bool :=
  mayDemandAction excussion hasTerm due notified &&
    decide (closing C true (creditorTerm due notified) < toDays (proceeded.getD t))

/-- Source: DL 47344/1966 [anexo] art. 652 n.º 2 (vigor 1900-01-01). The fiador may demand that the debtor be called upon to perform: he has the benefício da excussão, the obligation falls due only on that call, and more than a year has passed since he assumed the fiança. -/
def mayDemandInterpellation (excussion dueOnlyOnCall : Bool) (assumed t : Date) : Bool :=
  excussion && dueOnlyOnCall && yearsElapsed assumed 1 t

/-- Source: DL 47344/1966 [anexo] art. 652 n.º 2 (vigor 1900-01-01). "Sob igual cominação": the fiança lapses if the creditor, so asked on `demanded`, has not called upon the debtor in time. The paragraph does not say how long he has, so his last day is an input. -/
def fiancaLapsesNoCall (excussion dueOnlyOnCall : Bool) (assumed demanded creditorLastDay : Date)
    (called : Option Date) (t : Date) : Bool :=
  mayDemandInterpellation excussion dueOnlyOnCall assumed demanded &&
    decide (creditorLastDay < called.getD t)

/-- If the creditor is notified within a month of the due date, the one-month floor adds nothing: the
period ends two months after the due date. -/
theorem month_floor_idle_if_notified_early (due notified : Date) (hn : WF notified)
    (h : notified ≤ addMonths due 1) : (creditorTerm due notified).key = (addMonths due 2).key := by
  have h1 := addMonths_mono hn (Law.Civil.GeralObrigacoes.wf_addMonths due 1) h 1
  have h2 : (addMonths notified 1).key ≤ (addMonths due 2).key :=
    le_trans' h1 (addMonths_chain_le due 1 1)
  unfold creditorTerm dmax
  split
  · rename_i h3
    have h3' : (addMonths due 2).key ≤ (addMonths notified 1).key := h3
    omega
  · rfl

/-- Source: DL 47344/1966 [anexo] art. 654 (vigor 1900-01-01). The fiador of a future obligation may free himself on day `t`: only while the obligation has not come into being (`arisen`), and if the debtor's finances worsened so as to endanger his contingent rights, or if five years have passed since the fiança was given, or the other period that follows from the agreement (`agreedLastDay`). -/
def mayFreeHimself (given : Date) (arisen : Option Date) (debtorWorseOff : Bool)
    (agreedLastDay : Option Date) (t : Date) : Bool :=
  (match arisen with | none => true | some a => decide (t < a)) &&
    (debtorWorseOff || decide (agreedLastDay.getD (addYears given 5) < t))

/-! ## CC 659: consignação de rendimentos -/

/-- The two durations n.º 1 allows. -/
inductive Duration | years (n : Nat) | untilPayment
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] art. 659 n.ºs 1–2 (vigor 1900-01-01). Last day of the assignment of income by lapse of time: the agreed number of years or, if made until the debt is paid, none; on income from immovable property never more than fifteen years. -/
def consignmentTerm (start : Date) (d : Duration) (immovable : Bool) : Option Date :=
  match d, immovable with
  | .years n, true => some (addYears start (min n 15))
  | .years n, false => some (addYears start n)
  | .untilPayment, true => some (addYears start 15)
  | .untilPayment, false => none

/-- Source: DL 47344/1966 [anexo] art. 659 n.ºs 1–2 (vigor 1900-01-01). The assignment is still running on day `t`: not past its term, and the secured debt not yet paid (`paid`); payment also ends one made for a number of years, through CC 664.º and 730.º a). -/
def consignmentRunning (start : Date) (d : Duration) (immovable : Bool) (paid : Option Date) (t : Date) :
    Bool :=
  (match consignmentTerm start d immovable with | none => true | some e => decide (t ≤ e)) &&
    (match paid with | none => true | some p => decide (t ≤ p))

/-- On income from land or buildings the assignment ends within fifteen years even if the debt is
still unpaid, whatever the parties agreed. -/
theorem consignment_on_land_always_ends (start t : Date) (d : Duration) (paid : Option Date)
    (h : addYears start 15 < t) : consignmentRunning start d true paid t = false := by
  have key : ∀ n, n ≤ 15 → ¬ t ≤ addYears start n := by
    intro n hn hle
    have h1 : (addYears start n).key ≤ (addYears start 15).key := by
      rcases Nat.lt_or_eq_of_le hn with h' | h'
      · exact Nat.le_of_lt (addMonths_strict start (by omega))
      · rw [h']; exact Nat.le_refl _
    have h2 : t.key ≤ (addYears start n).key := hle
    have h3 : (addYears start 15).key < t.key := h
    omega
  cases d with
  | years n => simp [consignmentRunning, consignmentTerm, key (min n 15) (by omega)]
  | untilPayment => simp [consignmentRunning, consignmentTerm, key 15 (Nat.le_refl _)]

/-! ## CC 693: what a hipoteca secures beyond the capital -/

/-- Source: DL 47344/1966 [anexo] art. 693 n.ºs 1–2 (vigor 1900-01-01). Interest secured by the hipoteca, in twelfths of a cent: `annual` interest for the months owed, only so far as the register covers it (`registeredMonths`, `none` = interest not registered), and never more than three years, whatever was agreed. -/
def securedInterest12 (annual : Nat) (monthsOwed : Nat) (registeredMonths : Option Nat) : Nat :=
  annual * min monthsOwed (min (registeredMonths.getD 0) 36)

/-- Source: DL 47344/1966 [anexo] art. 693 n.ºs 1–2 (vigor 1900-01-01). Total secured, in twelfths of a cent: capital, the other accessories that appear in the register, and interest within the limit. -/
def secured12 (capital registeredAccessories annual monthsOwed : Nat) (registeredMonths : Option Nat) : Nat :=
  12 * (capital + registeredAccessories) + securedInterest12 annual monthsOwed registeredMonths

/-- Source: DL 47344/1966 [anexo] art. 693 n.º 3 (vigor 1900-01-01). Interest in debt that the first hipoteca leaves out, in twelfths of a cent: the limit does not prevent a new hipoteca from being registered for it. -/
def openToNewHipoteca12 (annual monthsOwed : Nat) (registeredMonths : Option Nat) : Nat :=
  annual * monthsOwed - securedInterest12 annual monthsOwed registeredMonths

/-- With interest fully registered, the hipoteca leaves some of it out exactly when more than three
years are owed. -/
theorem left_out_iff_over_three_years (annual monthsOwed reg : Nat) (h : 0 < annual)
    (hr : monthsOwed ≤ reg) :
    0 < openToNewHipoteca12 annual monthsOwed (some reg) ↔ 36 < monthsOwed := by
  unfold openToNewHipoteca12 securedInterest12
  simp only [Option.getD_some]
  rw [← Nat.mul_sub]
  constructor
  · intro h1
    have := Nat.pos_of_mul_pos_left h1
    omega
  · intro h1
    exact Nat.mul_pos h (by omega)

/-! ## CC 720: judicial reduction of a hipoteca -/

inductive Hipoteca | legal | judicial | voluntaria
  deriving DecidableEq, Repr

/-- What the applicant wants reduced. -/
inductive Target | bens | quantia
  deriving DecidableEq, Repr

structure Mortgage where
  kind : Hipoteca
  /-- The thing charged, or the amount secured, was specially indicated by agreement or judgment. -/
  speciallyIndicated : Bool
  initialDebt : Nat
  /-- Debt left after part performance or another cause of extinction. -/
  currentDebt : Nat
  /-- Value of the thing or right when the hipoteca was constituted. -/
  initialValue : Nat
  /-- Increase in value due to natural accessions or improvements only. -/
  gain : Nat
  /-- It charges more than one thing or right. -/
  severalThings : Bool
  /-- The single thing or right can be conveniently divided ("cómoda divisão"). -/
  divisible : Bool

/-- Source: DL 47344/1966 [anexo] art. 720 n.º 2 a) (vigor 1900-01-01). The debt is down to less than two thirds of its initial amount. -/
def debtGround (m : Mortgage) : Bool := decide (3 * m.currentDebt < 2 * m.initialDebt)

/-- Source: DL 47344/1966 [anexo] art. 720 n.º 2 b) (vigor 1900-01-01). Accessions or improvements raised the value by more than one third of the value at constitution. -/
def valueGround (m : Mortgage) : Bool := decide (m.initialValue < 3 * m.gain)

/-- Source: DL 47344/1966 [anexo] art. 720 n.ºs 1–3 (vigor 1900-01-01). The court may reduce the hipoteca at the request of an interested person: freely if it is legal or judicial and neither thing nor amount was specially indicated; otherwise, and always if voluntary, only on a ground of n.º 2. As to the property, a single thing or right must be conveniently divisible. -/
def reductionAdmissible (m : Mortgage) (interested : Bool) (target : Target) : Bool :=
  interested &&
    ((decide (m.kind ≠ .voluntaria) && !m.speciallyIndicated) || debtGround m || valueGround m) &&
    (decide (target = .quantia) || m.severalThings || m.divisible)

/-- The two grounds ask for different gains in the creditor's cover (value ÷ debt). With the value
unchanged, a) needs the cover to grow by more than one half; with the debt unchanged, b) needs it to
grow by more than one third. Cross-multiplied, with `V`, `D` initial and `D'`, `V + g` current. -/
theorem reduction_grounds_differ_in_cover (m : Mortgage) (hV : 0 < m.initialValue)
    (hD : 0 < m.initialDebt) :
    (debtGround m = true ↔ 3 * (m.initialValue * m.currentDebt) < 2 * (m.initialValue * m.initialDebt)) ∧
    (valueGround m = true ↔
      4 * (m.initialValue * m.initialDebt) < 3 * ((m.initialValue + m.gain) * m.initialDebt)) := by
  constructor
  · simp only [debtGround, decide_eq_true_eq]
    rw [show 3 * (m.initialValue * m.currentDebt) = m.initialValue * (3 * m.currentDebt) by
        simp [Nat.mul_left_comm],
      show 2 * (m.initialValue * m.initialDebt) = m.initialValue * (2 * m.initialDebt) by
        simp [Nat.mul_left_comm]]
    exact (Nat.mul_lt_mul_left hV).symm
  · simp only [valueGround, decide_eq_true_eq]
    rw [← Nat.mul_assoc, ← Nat.mul_assoc, Nat.mul_lt_mul_right hD]
    omega

/-- The grounds do not add up: a debt paid down to 70 % on a property improved by 30 % raises the
creditor's cover by some 86 %, more than either ground asks, and a voluntary hipoteca still cannot be
reduced by the court. -/
theorem better_cover_without_ground :
    let m : Mortgage := ⟨.voluntaria, false, 100, 70, 100, 30, true, true⟩
    reductionAdmissible m true .bens = false ∧ reductionAdmissible m true .quantia = false ∧
      3 * (m.initialValue * m.currentDebt) < 2 * ((m.initialValue + m.gain) * m.initialDebt) := by
  decide

end Law.Acts.DL_47344_1966.P001
