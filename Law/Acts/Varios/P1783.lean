import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1783: DL 329-A/1995 (CPC reform: transitional rules), DL 92/2010 (services directive),
# DL 296-A/1998 (access to higher education), DL 382/1999 (groundwater protection perimeters),
# DL 111-B/2017 (electronic invoicing in public contracts), Lei 58/2020 (beneficial-owner register)

## Articles formalized
* DL 329-A/1995 [decreto] art. 6 (adaptation of procedural periods to the continuity rule, brackets a)–f),
  exceptions of a) and n.º 2), art. 14 (multa of 3× to 10× the unpaid amounts capped at 20 UC; halt of the process
  for a missing initial preparo), art. 19 (citation regime in pending cases, 30 days after the despacho; notifications),
  art. 29 (renewal of the instance within 30 days of the final decision becoming final).
* DL 92/2010 [decreto] art. 22 n.º 2 (answer in 10 business days, or at most 5 for simple questions), art. 23 n.ºs 4–5
  (ASAE → AdC communication for art. 24 n.º 1 e)–g); DGAE report by end of 2022 and then every three years),
  art. 25 n.º 9 (60 / 40 split of municipal coimas), art. 28 (safety measures against a provider established in another
  Member State: pressupostos, 15 business days after notification, urgency exception).
* DL 296-A/1998 [corpo] art. 10 (CNAES: 3 + 2 members, president, 4-year mandate renewable once,
  replacement starts a new mandate; the wording in force from 2027-01-05), art. 20-A (substitution
  of entrance exams by foreign exams; n.º 5 bar; CNAES decisions by 31 May), art. 25 (minimum
  entrance-exam score ≥ 95 / 200), art. 26 (weights of the nota de candidatura, conversion of the
  secondary grade), art. 47 n.º 2 (validity of grade improvements obtained up to 2002-2003).
* DL 382/1999 [decreto] art. 1 (coverage: > 500 inhabitants or > 100 m³/day for all zones; every public-supply
  abstraction for the immediate zone), art. 10 (offences, coima frames in escudos, 60 / 40 split).
* DL 111-B/2017 [decreto] art. 9 (dates for receiving e-invoices and for using other invoicing mechanisms).
* Lei 58/2020 [decreto] art. 21 (three-year limit from entry into force for the coordination commission's proposals).

## Modelling choices and readings
* Counting of periods: each act has its own rule.
  - DL 329-A/1995 arts. 19 n.º 2 and 29 are procedural periods of 30 days. Art. 18 n.º 2 applies to
    those that begin under the new law «o nela estabelecido quanto ao modo de contagem», which is
    art. 144 CPC as amended by art. 1: «O prazo processual [...] é contínuo, suspendendo-se, no
    entanto, durante as férias judiciais», and an end on a day on which the courts are closed moves
    «para o primeiro dia útil seguinte». `cpcEnd C false` counts that way; the exceptions of n.º 1
    (six months or more, urgent proceedings) are not modelled. The preamble says the same:
    «restabelece-se a regra da continuidade dos prazos processuais, na sua forma mitigada (os prazos
    suspendem-se durante as férias judiciais)». The dates of the férias judiciais of the time are
    part of the calendar `C`.
    For art. 19 n.º 2 this is a reading. Its 30 days run from an order that was already given («em
    que já haja sido ordenada a citação pessoal»), so they may begin before the entry into force,
    and art. 18 n.º 1 leaves the periods «em curso» to the earlier rules, «incluindo as que
    respeitam ao modo da respectiva contagem». The new rules are used because it is the new law that
    creates this period. The alternative counts by the earlier rules a period that began before.
  - DL 92/2010 arts. 22 n.º 2 and 28 d) say «dias úteis»: business days are indices in a
    business-day calendar (`Nat`) supplied by the caller.
  - DL 111-B/2017: art. 470 of the CCP (`[anexo3]`) sends to art. 87 CPA «os prazos referidos no
    presente Código relativos aos procedimentos de formação de contratos». The dates of art. 9 of
    the decree are not in the Code: they mark when an obligation begins and when a permission ends,
    so nothing is counted and nothing is transferred, even if the date is a Sunday or a holiday.
  - DL 296-A/1998 (31 May of art. 20-A n.º 8; its art. 40 leaves the other dates to a yearly
    despacho), DL 92/2010 art. 23 n.º 5 and Lei 58/2020 art. 21 (three years) have no counting rule
    in the act: the date or the anniversary is the last day, with no transfer.
* Years are added by changing the year field (29 February not handled).
* DL 329-A/1995 art. 6: the exception in a) (secretaria, mero expediente, urgent processes) applies only to a);
  periods of 40 days or more are unchanged; `subsidiaryCPC` says whether art. 144 CPC applies subsidiarily.
* DL 329-A/1995 art. 14 n.º 2: «não podendo, todavia, exceder 20 UC» is read as prevailing over the triple floor, so
  for debts above 20/3 UC the frame collapses to exactly 20 UC (`multa_frame_collapses`). UC is a parameter.
* DL 329-A/1995 art. 19 n.º 2: the author may ask once the 30 days after the despacho have run out without citation
  (request date strictly after the end of that period). n.º 3: «remetido após a entrada em vigor»
  read as on or after that date.
* DL 92/2010 art. 28 n.º 1 b) (answer of the State of establishment) is modelled as a pressuposto, as the chapeau says.
* DL 296-A/1998 art. 10 is formalized in the wording that DL 214/2026 gives it, in force only from
  2027-01-05. The DB does not have the wording in force until then.
* DL 296-A/1998 art. 26: weights in milli-percent (`Rate`, 1 % = 1000), summing to 100 % because the formula integrates
  «exclusivamente» the three components; pré-requisitos weigh 0 when not required. The 0–20 → 0–200 conversion of
  n.º 4 is read as linear (the text does not give the formula), so a grade in hundredths gives `hundredths / 10` points.
* DL 382/1999 art. 1: flow in litres per day; thresholds strict («mais de», «superior a»).
* DL 382/1999 art. 10: amounts in escudos as written in the DB (no euro conversion in the text).
  N.º 3 punishes negligence and n.º 2 does not tell it from intent in the maximum, so DL 433/1982
  art. 17 n.º 4 halves the maximum for negligence (`coimaMaxEsc`); it says nothing of the minimum.

## Findings
* `single_exam_course_has_no_valid_formula` (depends on the reading), with
  `art20_allows_single_exam`: by DL 296-A/1998 art. 20 n.º 3 (vigor 2026-02-21) the number of exams
  that a course requires «não pode ser inferior a um nem superior a três», so it may be exactly one.
  But by art. 26 (vigor 2023-08-01) the exams have «um peso não inferior a 45 %» (n.º 1 b)) and «O
  peso de cada prova de ingresso referida na alínea b) do n.º 1 pode variar entre 15 % e 30 %»
  (n.º 3). If n.º 3 also binds the course with a single exam, its exam weighs at most 30 % and no
  formula is admissible: the weights alone then ask for two to four exams
  (`valid_weights_need_two_exams`, `valid_weights_at_most_four_exams`), and art. 20 n.º 3 allows
  three at most. If the later art. 20 n.º 3,
  by allowing a single exam, sets the 30 % ceiling aside in that case, that exam may weigh 45 % or
  more and the defect disappears. No paragraph of either article says so.

## Notes (not findings)
* DL 296-A/1998 art. 26: given the weights sum to 100 % with ≥ 40 % and ≥ 45 %, the 15 % ceiling on pré-requisitos is
  implied (`prereq_cap_redundant`); with n.º 2 the secondary grade weighs at most 50 % (`secondary_at_most_half`).
* DL 296-A/1998 art. 47 n.º 1 still points to «n.º 2 do artigo 26.º» for the recomputation of the secondary grade;
  in the current text that calculation is in n.º 4 (n.º 2 now compares weights). Stale cross-reference that changes
  nothing: extinct courses are only converted.
* DL 329-A/1995 art. 6 never shortens a period and lengthens it by at most 15 days (25 → 40) (`adapted_never_shorter`,
  `adapted_increase_le_15`), and is monotone (`adapted_monotone`).
* DL 382/1999 art. 10 n.º 1 b) still speaks of the «resolução do Conselho de Ministros prevista no
  n.º 1 do artigo 4.º», but since 2007-06-01 that n.º 1 says «através de portaria». The reference
  is out of date; `Breach.rcmCondition` stands for the act of art. 4 n.º 1, whatever its form.
* DL 382/1999 art. 10: the collective frame is 10× the individual minimum and 12× the individual maximum.
* DL 111-B/2017 art. 9: every transitional period had ended by the DB snapshot (`all_periods_expired_at_snapshot`).
* DL 92/2010 art. 25: n.º 8 sends the proceeds of coimas for «contraordenações económicas» to the RJCE split while n.º 9
  fixes 60 / 40 for municipal processes; n.º 9 is read as the special rule for municipal processes.

## Left out
DL 92/2010 art. 22 n.ºs 1, 3 (information duties), art. 23 n.ºs 1–3, 6 and art. 25 n.ºs 6–8 (competences);
DL 296-A/1998 art. 20-A n.ºs 2, 4, 6, 9 (homology criteria, conversion and validity fixed by the CNAES), art. 26 n.ºs 5–9
(scales, rules fixed by despacho or CNAES), art. 47 n.º 1; DL 382/1999 art. 10 n.º 4 (competence).
Triaged: DL 296-A/1998 art. 46, Lei 45/1985 arts. 26 and 89.
-/

namespace Law.Acts.Varios.P1783

open Law
open Law.Prazos (Cal cpcEnd)

/-- Add `k` years to a date (29 February not adjusted). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## DL 329-A/1995 — transitional rules of the CPC reform -/

/-- Source: DL 329-A/1995 [decreto] art. 6 n.º 1 (vigor 1999-01-01). Period of `d` days adapted to the continuity rule:
a) < 5 → 5 (unless `exemptA`: secretaria, mero expediente, urgent), b) 5–8 → 10, c) 9–12 → 15, d) 13–17 → 20,
e) 18–24 → 30, f) 25–39 → 40; only for diplomas to which art. 144 CPC applies subsidiarily (`subsidiaryCPC`), and
not to periods set directly by the constitutional-procedure laws (n.º 2, `constitutional`). -/
def adaptedPeriod (subsidiaryCPC constitutional exemptA : Bool) (d : Nat) : Nat :=
  if !subsidiaryCPC || constitutional then d
  else if d < 5 then (if exemptA then d else 5)
  else if d < 9 then 10
  else if d < 13 then 15
  else if d < 18 then 20
  else if d < 25 then 30
  else if d < 40 then 40
  else d

theorem adapted_never_shorter (s c e : Bool) (d : Nat) : d ≤ adaptedPeriod s c e d := by
  unfold adaptedPeriod
  repeat (first | omega | split)

theorem adapted_increase_le_15 (s c e : Bool) (d : Nat) : adaptedPeriod s c e d ≤ d + 15 := by
  unfold adaptedPeriod
  repeat (first | omega | split)

theorem adapted_increase_15_at_25 : adaptedPeriod true false false 25 = 40 := by decide

theorem adapted_monotone (s c e : Bool) (d₁ d₂ : Nat) (h : d₁ ≤ d₂) :
    adaptedPeriod s c e d₁ ≤ adaptedPeriod s c e d₂ := by
  unfold adaptedPeriod
  repeat (first | omega | split)

/-- Source: DL 329-A/1995 [decreto] art. 14 n.º 2 (vigor 1996-09-30). Lower end of the multa: triple of the unpaid
amounts, but never above 20 UC (the cap prevails). -/
def multaMin (debt uc : Cents) : Cents := min (3 * debt) (20 * uc)

/-- Source: DL 329-A/1995 [decreto] art. 14 n.º 2 (vigor 1996-09-30). Upper end of the multa: ten times the unpaid
amounts, never above 20 UC. -/
def multaMax (debt uc : Cents) : Cents := min (10 * debt) (20 * uc)

/-- Source: DL 329-A/1995 [decreto] art. 14 n.º 2 (vigor 1996-09-30). A multa fixed by the judge is admissible. -/
def multaValid (debt uc m : Cents) : Prop := multaMin debt uc ≤ m ∧ m ≤ multaMax debt uc

theorem multa_frame_nonempty (debt uc : Cents) (h : 0 ≤ debt) : multaMin debt uc ≤ multaMax debt uc := by
  unfold multaMin multaMax; unfold Cents at *; omega

/-- Above 20/3 UC of debt the frame is the single value 20 UC (below the triple). -/
theorem multa_frame_collapses (debt uc m : Cents) (hu : 0 ≤ uc) (h : 20 * uc ≤ 3 * debt) :
    multaValid debt uc m ↔ m = 20 * uc := by
  unfold multaValid multaMin multaMax; unfold Cents at *; omega

/-- Source: DL 329-A/1995 [decreto] art. 14 n.º 1 (vigor 1996-09-30). A procedural cominação for non-payment of
preparos or costs survives only for the preparo para despesas or the n.º 3 case. -/
def cominacaoSurvives (preparoDespesas initialPreparoCase : Bool) : Bool :=
  preparoDespesas || initialPreparoCase

/-- Party that owed the initial preparo. -/
inductive PreparoParty | autor | requerenteCautelar | exequente | other

/-- Source: DL 329-A/1995 [decreto] art. 14 n.º 3 (vigor 1996-09-30). The process does not proceed while the initial
preparo of the autor, requerente of a procedimento cautelar or exequente, and the n.º 2 multa, are not both paid. -/
def processHalted (missingInitialPreparo : Bool) (p : PreparoParty) (preparoPaid multaPaid : Bool) : Bool :=
  let covered := match p with
    | .other => false
    | _ => true
  missingInitialPreparo && covered && !(preparoPaid && multaPaid)

/-- Source: DL 329-A/1995 [decreto] art. 19 n.º 1 (vigor 1996-09-30). In pending cases where citation has not yet been
ordered, the new citation regime applies. -/
def newCitationRegimeApplies (pending citationOrdered : Bool) : Bool := pending && !citationOrdered

/-- Source: DL 329-A/1995 [decreto] art. 19 n.º 2; DL 329-A/1995 [decreto] art. 18 n.º 2 (vigor
1996-09-30); DL 329-A/1995 [decreto] art. 1, for CPC 144 n.ºs 1 and 2 (vigor 1900-01-01). In pending
cases with personal citation already ordered, the author may ask for citation under the new law once
30 days after the despacho ran out without it. -/
def authorMayRequestNewCitation (C : Cal) (pending personalOrdered effected : Bool)
    (despacho request : Date) : Bool :=
  pending && personalOrdered && !effected &&
    decide (cpcEnd C false despacho.toDays 30 < request.toDays)

/-- Source: DL 329-A/1995 [decreto] art. 19 n.º 3 (vigor 1996-09-30). Notifications in pending cases whose expediente
is sent on or after the entry into force follow arts. 253–260 CPC as amended. -/
def notificationNewRegime (pending : Bool) (entry dispatched : Date) : Bool :=
  pending && decide (entry ≤ dispatched)

/-- Source: DL 329-A/1995 [decreto] art. 29; DL 329-A/1995 [decreto] art. 18 n.º 2 (vigor
1996-09-30); DL 329-A/1995 [decreto] art. 1, for CPC 144 n.ºs 1 and 2 (vigor 1900-01-01). Renewal of
the instance: case covered by art. 28, the missing pressuposto is curable under the new law, and the
request comes within 30 days of the res judicata. -/
def mayRenewInstance (C : Cal) (coveredByArt28 curable : Bool) (transito request : Date) : Bool :=
  coveredByArt28 && curable && decide (transito ≤ request) &&
    decide (request.toDays ≤ cpcEnd C false transito.toDays 30)

/-! ## DL 92/2010 — services -/

/-- Source: DL 92/2010 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Maximum business days to answer a request for
information or complaint: 10, or at most 5 when the simplicity of the question justifies it. -/
def answerDeadline (simple : Bool) : Nat := if simple then 5 else 10

/-- Source: DL 92/2010 [decreto] art. 22 n.º 2 (vigor 1900-01-01). The answer is compliant: in time (business-day
indices) and identifying the steps taken. -/
def answerCompliant (simple identifiesSteps : Bool) (receivedBD answeredBD : Nat) : Bool :=
  identifiesSteps && decide (answeredBD ≤ receivedBD + answerDeadline simple)

/-- Source: DL 92/2010 [decreto] art. 23 n.º 4 (vigor 2019-06-18). ASAE must communicate to the Autoridade da
Concorrência conduct that may open proceedings under art. 24 n.º 1 e) to g). -/
def mustNotifyAdC (detectedByASAE : Bool) (alinea : Char) : Bool :=
  detectedByASAE && (alinea == 'e' || alinea == 'f' || alinea == 'g')

/-- Source: DL 92/2010 [decreto] art. 23 n.º 5 (vigor 2019-06-18). Years whose end is a deadline for the DGAE report on
Regulation 2018/302: 2022, then every three years. -/
def reportYear (y : Nat) : Bool := 2022 ≤ y && (y - 2022) % 3 == 0

/-- Source: DL 92/2010 [decreto] art. 23 n.º 5 (vigor 2019-06-18). Deadline of the `k`-th report (k = 0 for 2022). -/
def reportDeadline (k : Nat) : Date := ⟨2022 + 3 * k, 12, 31⟩

theorem reportDeadline_is_reportYear (k : Nat) : reportYear (reportDeadline k).y = true := by
  simp [reportYear, reportDeadline]

/-- Source: DL 92/2010 [decreto] art. 25 n.º 9 a) (vigor 2021-07-28). Share of the State (or Autonomous Region) in
coimas of municipal processes: 60 % (exact, units of 10⁻⁵ cent). -/
def municipalCoimaStateShare (x : Cents) : Int := scaled x 60000

/-- Source: DL 92/2010 [decreto] art. 25 n.º 9 b) (vigor 2021-07-28). Share of the municipalities: 40 %. -/
def municipalCoimaMunicipalShare (x : Cents) : Int := scaled x 40000

theorem municipal_split_total (x : Cents) :
    municipalCoimaStateShare x + municipalCoimaMunicipalShare x = scaled x 100000 := by
  simp only [municipalCoimaStateShare, municipalCoimaMunicipalShare, scaled]; unfold Cents at *; omega

/-- Facts of a proposed safety measure against a provider established in another Member State. -/
structure SafetyMeasureCase where
  harmonised : Bool                  -- Member States harmonised the safety regimes
  urgent : Bool
  requestedEstablishmentState : Bool -- a)
  establishmentStateAnswered : Bool  -- b) measures or reasons communicated
  notifiedCommissionEtc : Bool       -- c)
  notificationBD : Nat               -- business-day index of the c) notification
  applicationBD : Nat
  principlesArt8 : Bool              -- e)
  moreProtective : Bool              -- f)
  urgentNotifiedImmediately : Bool   -- n.º 2

/-- Source: DL 92/2010 [decreto] art. 28 n.ºs 1–2 (vigor 1900-01-01). The measure may be applied: no harmonisation,
e) and f) always; a)–c) and 15 business days after the c) notification, except in urgency where immediate
notification of the Commission and the State of establishment replaces a)–d). -/
def mayApplySafetyMeasure (c : SafetyMeasureCase) : Bool :=
  !c.harmonised && c.principlesArt8 && c.moreProtective &&
  (if c.urgent then c.urgentNotifiedImmediately
   else c.requestedEstablishmentState && c.establishmentStateAnswered && c.notifiedCommissionEtc &&
        decide (c.notificationBD + 15 ≤ c.applicationBD))

theorem nonurgent_waits_15 (c : SafetyMeasureCase) (h : mayApplySafetyMeasure c = true) (hu : c.urgent = false) :
    c.notificationBD + 15 ≤ c.applicationBD := by
  simp [mayApplySafetyMeasure, hu] at h
  omega

/-! ## DL 296-A/1998 — access to higher education -/

/-- Composition of a CNAES. -/
structure Cnaes where
  fromList : Nat              -- members chosen from the joint list
  listSize : Nat
  byMinister : Nat
  presidentFromMinisterGroup : Bool

/-- Source: DL 296-A/1998 [corpo] art. 10 n.ºs 1–3 (vigor 2027-01-05). Five members: three from a list of six
names, two chosen by the minister; the president from the latter. -/
def cnaesValid (c : Cnaes) : Prop :=
  c.fromList = 3 ∧ c.listSize = 6 ∧ c.byMinister = 2 ∧ c.presidentFromMinisterGroup = true

/-- Source: DL 296-A/1998 [corpo] art. 10 n.ºs 4–5 (vigor 2027-01-05). After `served` full mandates, a member may be
renewed only if fewer than two (four years, renewable once); a replacement after early cessation starts a new
four-year mandate. -/
def mayBeRenewed (served : Nat) : Bool := served < 2

/-- Source: DL 296-A/1998 [corpo] art. 10 n.ºs 4–5 (vigor 2027-01-05). End year of a mandate (including a
replacement's new mandate) starting in `start`. -/
def mandateEnd (start : Nat) : Nat := start + 4

theorem cnaes_has_five (c : Cnaes) (h : cnaesValid c) : c.fromList + c.byMinister = 5 := by
  unfold cnaesValid at h; omega

/-- Source: DL 296-A/1998 [corpo] art. 20-A n.º 1 (vigor 2023-08-01). A final exam of a foreign course equivalent to
Portuguese secondary education may replace an entrance exam if of national scope or recognition and homologous. -/
def foreignExamSubstitutes (equivalentCourse nationalScope homologous : Bool) : Bool :=
  equivalentCourse && nationalScope && homologous

/-- Source: DL 296-A/1998 [corpo] art. 20-A n.º 5 (vigor 2023-08-01). A student using art. 20-A cannot use the
art. 19 entrance exam for which a qualifying homologous exam was taken. -/
def mayUseArt19Exam (usesSubstitution tookQualifyingHomologous : Bool) : Bool :=
  !(usesSubstitution && tookQualifyingHomologous)

/-- Source: DL 296-A/1998 [corpo] art. 20-A n.º 8 (vigor 2023-08-01). CNAES decisions under n.º 6 are due by 31 May of
the year of the candidature. -/
def cnaesDecisionTimely (year : Nat) (d : Date) : Bool := decide (d ≤ ⟨year, 5, 31⟩)

/-- Source: DL 296-A/1998 [corpo] art. 25 n.º 2 (vigor 2003-02-12). A minimum entrance-exam score fixed by an
establishment is lawful only if at least 95 on the 0–200 scale. -/
def minimumEntryScoreValid (m : Nat) : Bool := 95 ≤ m && m ≤ 200

/-- Source: DL 296-A/1998 [corpo] art. 25 n.º 1 (vigor 2003-02-12). The candidate reaches the minimum fixed for the
course (art. 24 a), c)). -/
def reachesMinimum (score minimum : Nat) : Bool := minimum ≤ score

theorem below_95_never_enough (m s : Nat) (hm : minimumEntryScoreValid m = true) (hs : s < 95) :
    reachesMinimum s m = false := by
  simp [minimumEntryScoreValid, reachesMinimum] at *; omega

/-- Weights of a nota de candidatura (milli-percent). -/
structure Weights where
  secondary : Rate
  exams : List Rate
  prereq : Rate     -- 0 when no pré-requisitos are required

/-- Total weight of the entrance exams. -/
def examsTotal (l : List Rate) : Rate := l.foldr (· + ·) 0

/-- Source: DL 296-A/1998 [corpo] art. 26 n.ºs 1–3 (vigor 2023-08-01). Admissible weights: the three components only
(sum 100 %), secondary ≥ 40 %, exams ≥ 45 % in total and not below the secondary, pré-requisitos between 0 and 15 %,
each exam between 15 % and 30 %. -/
def weightsValid (w : Weights) : Prop :=
  w.secondary + examsTotal w.exams + w.prereq = 100000 ∧ 40000 ≤ w.secondary ∧ 45000 ≤ examsTotal w.exams ∧
  0 ≤ w.prereq ∧ w.prereq ≤ 15000 ∧ w.secondary ≤ examsTotal w.exams ∧
  ∀ p ∈ w.exams, 15000 ≤ p ∧ p ≤ 30000

/-- Source: DL 296-A/1998 [corpo] art. 26 n.º 1 (vigor 2023-08-01). Nota de candidatura (exact, in units of
milli-percent × points): weighted sum of the secondary grade, the exam grades and the pré-requisitos. -/
def notaCandidatura (w : Weights) (secondary prereq : Int) (examScores : List Int) : Int :=
  w.secondary * secondary + w.prereq * prereq + ((w.exams.zip examScores).map (fun (a, b) => a * b)).foldr (· + ·) 0

/-- Source: DL 296-A/1998 [corpo] art. 26 n.º 4 (vigor 2023-08-01). Secondary grade on the 0–200 scale from the grade
in hundredths of the 0–20 scale: truncated to tenths (no rounding), linear conversion. -/
def secondaryPoints (hundredths : Nat) : Nat := hundredths / 10

/-- Source: DL 296-A/1998 [corpo] art. 20 n.º 3 (vigor 2026-02-21). Number of entrance exams a course may require:
not fewer than one nor more than three. -/
def examCountAllowed (n : Nat) : Bool := 1 ≤ n && n ≤ 3

theorem art20_allows_single_exam : examCountAllowed 1 = true := by decide

theorem examsTotal_le (l : List Rate) (h : ∀ p ∈ l, p ≤ 30000) : examsTotal l ≤ 30000 * l.length := by
  induction l with
  | nil => simp [examsTotal]
  | cons a t ih =>
    have ha := h a (by simp)
    have := ih (fun p hp => h p (by simp [hp]))
    simp [examsTotal, List.foldr] at *
    unfold Rate at *
    omega

theorem examsTotal_ge (l : List Rate) (h : ∀ p ∈ l, 15000 ≤ p) : 15000 * l.length ≤ examsTotal l := by
  induction l with
  | nil => simp [examsTotal]
  | cons a t ih =>
    have ha := h a (by simp)
    have := ih (fun p hp => h p (by simp [hp]))
    simp [examsTotal, List.foldr] at *
    unfold Rate at *
    omega

/-- Finding (depends on the reading): art. 20 n.º 3 allows a single exam, but no weighting is
admissible for it if the 30 % ceiling of art. 26 n.º 3 also binds that case. There is no defect if
the later art. 20 n.º 3 sets the ceiling aside there. -/
theorem single_exam_course_has_no_valid_formula (w : Weights) (h1 : w.exams.length = 1) : ¬ weightsValid w := by
  intro ⟨_, _, h45, _, _, _, hp⟩
  have := examsTotal_le w.exams (fun p hm => (hp p hm).2)
  rw [h1] at this
  unfold Rate at *
  omega

/-- With the 30 % ceiling of art. 26 n.º 3 binding in every case (see the finding above). -/
theorem valid_weights_need_two_exams (w : Weights) (h : weightsValid w) : 2 ≤ w.exams.length := by
  obtain ⟨_, _, h45, _, _, _, hp⟩ := h
  have := examsTotal_le w.exams (fun p hm => (hp p hm).2)
  unfold Rate at *
  omega

theorem valid_weights_at_most_four_exams (w : Weights) (h : weightsValid w) : w.exams.length ≤ 4 := by
  obtain ⟨hs, h40, _, h0, _, _, hp⟩ := h
  have := examsTotal_ge w.exams (fun p hm => (hp p hm).1)
  unfold Rate at *
  omega

theorem prereq_cap_redundant (w : Weights) (hs : w.secondary + examsTotal w.exams + w.prereq = 100000)
    (h40 : 40000 ≤ w.secondary) (h45 : 45000 ≤ examsTotal w.exams) : w.prereq ≤ 15000 := by
  unfold Rate at *; omega

theorem secondary_at_most_half (w : Weights) (h : weightsValid w) : w.secondary ≤ 50000 := by
  obtain ⟨hs, _, _, h0, _, hle, _⟩ := h
  unfold Rate at *; omega

/-- Source: DL 296-A/1998 [corpo] art. 47 n.º 2 (vigor 2004-07-05). A secondary-grade improvement obtained through an
equivalence exam under the original art. 42 n.º 1 keeps its validity if obtained in a school year starting no later
than 2002 (2002-2003 inclusive). -/
def improvementKeepsValidity (schoolYearStart : Nat) (viaEquivalenceExam : Bool) : Bool :=
  viaEquivalenceExam && decide (schoolYearStart ≤ 2002)

/-! ## DL 382/1999 — groundwater protection perimeters -/

/-- Source: DL 382/1999 [decreto] art. 1 n.º 2 (vigor 1900-01-01). Abstraction for public supply of drinking water
covered for all protection zones: more than 500 inhabitants or flow above 100 m³/day (100 000 l/day). -/
def coveredAllZones (publicDrinkingSupply : Bool) (inhabitants flowLitresPerDay : Nat) : Bool :=
  publicDrinkingSupply && (500 < inhabitants || 100000 < flowLitresPerDay)

/-- Source: DL 382/1999 [decreto] art. 1 n.º 3 (vigor 1900-01-01). Every public drinking-water abstraction is covered
for the delimitation of the immediate protection zone. -/
def coveredImmediateZone (publicDrinkingSupply : Bool) : Bool := publicDrinkingSupply

theorem all_zones_implies_immediate (s : Bool) (i f : Nat) (h : coveredAllZones s i f = true) :
    coveredImmediateZone s = true := by
  cases s <;> simp_all [coveredAllZones, coveredImmediateZone]

/-- Breach giving rise to an offence under DL 382/1999 art. 10. -/
inductive Breach
  | art6 (n : Nat)  -- interdiction of art. 6 n.º n
  | rcmCondition    -- interdiction or condition of the RCM of art. 4 n.º 1

/-- Source: DL 382/1999 [decreto] art. 10 n.ºs 1, 3 (vigor 1900-01-01). Offences: breach of art. 6 n.ºs 1, 3, 5, 6 or of
the RCM conditions; negligence is punishable, and only lowers the maximum (`coimaMaxEsc`). -/
def isOffence : Breach → Bool
  | .art6 n => n == 1 || n == 3 || n == 5 || n == 6
  | .rcmCondition => true

/-- Source: DL 382/1999 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Coima minimum in escudos. -/
def coimaMinEsc (collective : Bool) : Nat := if collective then 50000 else 5000

/-- Source: DL 382/1999 [decreto] art. 10 n.os 2 and 3 (vigor 1900-01-01); DL 433/1982 [corpo]
art. 17 n.º 4 (vigor 2002-01-01). Coima maximum in escudos, half of it for negligence. -/
def coimaMaxEsc (collective negligent : Bool) : Nat :=
  let maximo := if collective then 9000000 else 750000
  if negligent then maximo / 2 else maximo

/-- Source: DL 382/1999 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Admissible coima. -/
def coimaValid (collective negligent : Bool) (c : Nat) : Bool :=
  coimaMinEsc collective ≤ c && c ≤ coimaMaxEsc collective negligent

theorem collective_frame_ratios (negligent : Bool) :
    coimaMinEsc true = 10 * coimaMinEsc false ∧
      coimaMaxEsc true negligent = 12 * coimaMaxEsc false negligent := by
  cases negligent <;> decide

/-- The coima of 750 000$00 is within the frame of a natural person only for intent. -/
example : coimaValid false false 750000 = true ∧ coimaValid false true 750000 = false := by decide

/-- Source: DL 382/1999 [decreto] art. 10 n.º 5 (vigor 1900-01-01). Proceeds: 60 % to the State, 40 % to the
processing entity (exact, units of 10⁻⁵ of the currency unit). -/
def coimaShares (x : Int) : Int × Int := (scaled x 60000, scaled x 40000)

/-! ## DL 111-B/2017 — electronic invoicing -/

/-- Source: DL 111-B/2017 [decreto] art. 9 n.ºs 1–2 (vigor 2025-03-11). Date from which a contraente público must
receive and process e-invoices: 2019-04-18, or 2020-04-18 if not within art. 2 n.º 1 a) or d) CCP. -/
def eInvoiceObligationFrom (inArt2aOrD : Bool) : Date :=
  if inArt2aOrD then ⟨2019, 4, 18⟩ else ⟨2020, 4, 18⟩

/-- Source: DL 111-B/2017 [decreto] art. 9 n.ºs 1–2 (vigor 2025-03-11). The contraente público is bound on date `t`. -/
def mustReceiveEInvoices (inArt2aOrD : Bool) (t : Date) : Bool := decide (eInvoiceObligationFrom inArt2aOrD ≤ t)

/-- Source: DL 111-B/2017 [decreto] art. 9 n.ºs 3–4 (vigor 2025-03-11). Last day on which a cocontratante may use
other invoicing mechanisms: 2020-12-31, or 2025-12-31 for SMEs and public entities as cocontratantes. -/
def otherInvoicingUntil (smeOrPublic : Bool) : Date :=
  if smeOrPublic then ⟨2025, 12, 31⟩ else ⟨2020, 12, 31⟩

/-- Source: DL 111-B/2017 [decreto] art. 9 n.ºs 3–5 (vigor 2025-03-11). The cocontratante may use other mechanisms on
`t`, and then may not be discriminated against (n.º 5). -/
def mayUseOtherInvoicing (smeOrPublic : Bool) (t : Date) : Bool := decide (t ≤ otherInvoicingUntil smeOrPublic)

/-- Source: DL 111-B/2017 [decreto] art. 9 n.º 6 (vigor 2025-03-11). Pending CCP offence proceedings in the
instruction phase at ASAE on the entry into force are sent to IMPIC. -/
def sentToIMPIC (pendingInstructionAtASAE : Bool) : Bool := pendingInstructionAtASAE

theorem all_periods_expired_at_snapshot (s : Bool) : mayUseOtherInvoicing s snapshot = false := by
  cases s <;> decide

/-! ## Lei 58/2020 -/

/-- Source: Lei 58/2020 [decreto] art. 25 (vigor 1900-01-01). «no dia seguinte ao da sua
publicação», which was on 2020-08-31 (title of the act in the DB). -/
def lei58Entry : Date := ⟨2020, 9, 1⟩

/-- Source: Lei 58/2020 [decreto] art. 21 (vigor 1900-01-01). Last day for the coordination
commission to propose measures or amendments: three years from the entry into force of the law. -/
def proposalDeadline : Date := addYears lei58Entry 3

/-- The period is over. -/
theorem proposalDeadline_eq : proposalDeadline = ⟨2023, 9, 1⟩ := by decide

/-- Source: Lei 58/2020 [decreto] art. 21 (vigor 1900-01-01). A proposal made on `d` is within the period. -/
def proposalTimely (d : Date) : Bool :=
  decide (lei58Entry ≤ d) && decide (d ≤ proposalDeadline)

end Law.Acts.Varios.P1783
