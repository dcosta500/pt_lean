import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos
import Law.Eleicoes.Hondt

/-!
# Lei n.º 169/99 (quadro de competências e regime de funcionamento dos órgãos das autarquias locais), batch 007

## Formalized (ctx `corpo`)
arts. 5, 6, 7, 8, 10, 11, 25, 27, 29, 43, 44, 46, 47, 57, 59, 60, 61, 75, 76, 77, 78, 102.

## Modelling choices and readings
* General rule, art. 99-A (vigor 2002-01-16): «Salvo disposição em contrário, os prazos previstos na
  presente lei são contínuos.» So no day suspends a period. The article does not say whether the day
  of the event counts, nor what happens when the end falls on a closed day. Both are
  read as filled by the CPA, which applies to the organs of the autarquias (DL 4/2015 [anexo] art. 2
  n.ºs 1 and 4 b)): the day of the event is not counted (art. 87 b)) and an end on a day on which
  the service is closed moves to the next working day (87 f)). Other reading: the Código Civil fills
  them (arts. 279 b) and e) and 296). The day of the event is not counted either, but an end on a
  Saturday does not move.
* The transfer (`fimPrazo`) applies to the acts done before an organ or service, and to the act by
  which the Government or the câmara marks the elections: the 30 days of arts. 11 n.º 2, 29 n.º 2
  and 47 n.º 2, the 8 days of art. 29 n.º 3 and the 30 days to justify an absence (art. 76 n.º 5).
* No transfer for the rest, so the end may be a Sunday or a holiday: the convocations and first
  meetings (7, 25, 43, 61) and the installations (8, 44, 60), which are days for a meeting or for
  calling the people elected, not for an act before a service; the days on which the elections are
  held (6, 11, 29, 47, 59), usually a Sunday; the six months of the commission (6 n.º 4) and the
  days of suspension or absence (77, 78), which are durations. Art. 77 n.º 4 has its own rule for
  the day after the 365 days: «no primeiro dia útil seguinte» (`limiteRetoma`, a working day of the
  calendar).
* Electors are `Nat`. Days are `Nat` day numbers; "nos cinco dias subsequentes ao do apuramento"
  (art. 7 n.º 2, art. 43 n.º 2) is read as days `a … a+5`: the words fix the last day, and
  convening on the day of the count harms no one. The literal reading, not taken, starts on `a+1`.
  The fallback "nos cinco dias imediatamente seguintes ao esgotamento do prazo" (n.º 3) is
  `a+6 … a+10`, and only if the president did not convene in `a … a+5` («Na falta de convocação no
  prazo»).
* "até ao 20.º dia posterior" (arts. 8, 44) and "no prazo de 20 dias a contar" (art. 60) are both
  read as `≤ a+20`. "nos cinco dias imediatos à constituição" (arts. 25, 61) is `c+1 … c+5`; "com,
  pelo menos, dois dias de antecedência" is `conv + 2 ≤ meeting`.
* Art. 5: "por cada 10000 eleitores para além daquele número" counts complete tranches of 10 000 above 30 000.
* Art. 27: area is in hectares (100 km² = 10 000 ha) so "mais de … 100 km2" is exact. The 12 % budget cap is
  `100·cost ≤ 12·receita` and `100·cost ≤ 12·orçamento` (both limits, "nem"). Art. 27 n.º 3 d) "mais dois vogais" is
  read as two vogais in total (`extraVogaisMax`); the cumulative reading (c) + d)) is `extraVogaisCumulative`, and
  `vogais_readings_differ_iff` gives exactly where they differ (> 20 000 electors and > 100 km²). Not a finding: the
  text does not settle it and the max reading is the natural one. n.º 7 (which electoral roll counts) is left to the
  caller (the electors input). n.º 8: the half-time base is half the escalão of Lei 11/96 art. 5 n.º 1 (escalão is a
  parameter, not read); rounding to the cent is not stated, `Int` division is used.
* Arts. 11, 47, 59 n.º 2 ("desde que não esteja em efectividade de funções a maioria do número legal de membros"):
  trigger is `2·inOffice ≤ legal`. Art. 10/46 n.º 2 destitution "maioria do número legal": `2·votes > legal`.
* Arts. 10/46 n.ºs 3 and 4: the chain of n.º 3 says who presides. "ausência simultânea de todos ou
  da maioria dos membros da mesa" = ≥ 2 of 3 absent, and then the assembly elects as many members as
  are missing; an elected one presides only if the three are absent. The text does not say whether a
  member elected for the meeting may preside ahead of the secretary present; the module reads n.º 3
  as the rule.
* Art. 76 n.ºs 5 to 7: an unjustified absence is renúncia only after the 30 days; one justified in
  time, only once the organ has refused the justification. A paper or a decision dated after `hoje`
  does not exist yet.
* Art. 6 n.º 4/5: the six-month limit is computed with a calendar `addMonths` (day clamped to month end); the
  antecedence of marking under the local electoral law is a parameter. `marking_window_nonempty` uses the 80 days of
  LO 1/2001 art. 15 n.º 1 (read this session; that article speaks of *general* elections, so its use for the new
  elections of art. 6 n.º 5 is an assumption).
* Art. 102: "entra em vigor 30 dias após a sua publicação" read as publication date + 30 days; publication date
  1999-09-18 from the DB header. It fixes the day on which the act starts to bind: no transfer.
* Art. 59 n.º 7: the 5-member commission of n.º 6 b) is allocated by `Law.Eleicoes.Hondt.hondt` (seat-by-seat
  D'Hondt, with that module's non-statutory lowest-index fallback for equal-vote ties).

## Notes (not findings)
* `boundary_5000_mismatch`: art. 5 n.º 1 puts a freguesia with exactly 5 000 electors in the smaller tier (9 assembly
  members) while art. 6 n.º 2 gives it the larger commission (5 members, "igual ou superior, a 5000"). Harmless.
* Arts. 11 n.º 2, 47 n.º 2, 59 n.º 2 say "sem prejuízo do disposto no artigo 99.º"; the DB marks art. 99 (no
  intercalary elections in the six months before/after general elections) as revoked. Not modelled.
* LO 1/2001, later than this act, rules some of the same cases otherwise. The definitions keep the
  letter of Lei 169/99:
  - art. 222 n.º 2: the member of the Government marks intercalary elections (art. 29 n.º 2 here:
    the câmara);
  - art. 222 n.º 3: no intercalary elections in the six months before the end of the term for the
    general elections nor in the six after them (no such limit here);
  - art. 223 n.º 2: until the commission is designated, the members of the executive in office are
    automatically a comissão administrativa, with no minimum number;
  - art. 224 n.º 1, to which art. 37 n.º 4 sends when lists are missing or rejected: three members
    in a freguesia (art. 6 n.º 2 here: three or five);
  - art. 37 n.º 2: the new election is held up to the 6th month after the general ones if no list
    was presented, up to the 3rd if rejected or withdrawn (art. 6 n.ºs 5 and 6 here: 70 days before
    the end of the commission, or the 30 days that follow);
  - art. 228: in intercalary elections the periods in days of that law are cut by 25 % (the 80 days
    of marking are taken here without the cut).
* `five_member_council_no_auto_commission`: in a 5-member câmara (art. 57 f)), the n.º 2 trigger of art. 59 implies at
  most 2 members in office, so the automatic commission of n.º 6 a) (≥ 3 members) can never arise from n.º 2 there; only
  n.º 3 (vacancy of the presidency) can reach a). By the letter of n.º 6, with fewer than three in
  office no body acts until the n.º 6 b) commission is appointed. The later LO 1/2001 art. 223
  n.º 2 fills this: the members in office, whatever their number. `councilInterim` keeps the letter
  of this act.
* Arts. 11, 47 and 59 set no deadline for the president's communication (art. 29 n.º 3 sets 8 days for the
  freguesia executive), and art. 59 n.º 2 sets no deadline for the Government's marking (arts. 11/47: 30 days).
  `parish_executive_chain_bounds` bounds the art. 29 chain; arts. 11/47/59 have no such bound.
* Art. 10 n.º 1 does not say the mesa election is secret (art. 46 n.º 1 does); art. 9 n.º 1 (read this session)
  provides "escrutínio secreto" for the first election of the freguesia mesa.
* `most_voted_gets_commission_seat`: with a strict plurality, the party that indicates the commission president
  (art. 59 n.º 7) always holds a seat in it; with a tie for first place "mais votada" is undetermined.
* Arts. 77 n.º 3 c) (absence "superior a 30 dias" as a suspension motive) and 78 (substitution for absences "até 30
  dias") partition absences (`absence_regimes_partition`).

## Findings
None.

## Left out
Art. 6 n.º 3 (câmara "deve tomar em consideração" past results: judgment), art. 8/44/60 n.ºs 2–3 (documentation of
the act), art. 57 n.º 3 (designation of the vice-president), art. 59 n.º 6 b) nomination procedure, art. 75 n.º 1,
art. 76 n.ºs 1–3 and the meeting of n.º 7, art. 77 n.ºs 1–2, 6–7 (procedure), art. 79
substitution order (outside the batch).
-/

namespace Law.Acts.Lei_169_1999.P007

open Law
open Law.Prazos (Cal roll roll_mono roll_self addMonths calendario)

/-- Source: Lei 169/1999 [corpo] art. 99-A (vigor 2002-01-16); DL 4/2015 [anexo] art. 87 b) and f).
Last day of a period of `dias` consecutive days after `inicio`, moved to the next working day if the
service is closed. -/
def fimPrazo (C : Cal) (inicio dias : Nat) : Nat := roll C.opn (inicio + dias)

/-! ## Art. 5.º — Composição da assembleia de freguesia -/

/-- Source: Lei 169/1999 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Base size of the assembleia de freguesia: 19 above
20 000 electors, 13 above 5 000, 9 above 1 000, 7 otherwise. -/
def assemblyBase (e : Nat) : Nat :=
  if 20000 < e then 19 else if 5000 < e then 13 else if 1000 < e then 9 else 7

/-- Source: Lei 169/1999 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Size of the assembleia de freguesia: above 30 000
electors, one more per complete 10 000 beyond 30 000; n.º 3: an even result is increased by one. -/
def assemblySize (e : Nat) : Nat :=
  if 30000 < e then
    (if (19 + (e - 30000) / 10000) % 2 = 0 then 19 + (e - 30000) / 10000 + 1 else 19 + (e - 30000) / 10000)
  else assemblyBase e

/-- The assembly always has an odd number of members. -/
theorem assemblySize_odd (e : Nat) : assemblySize e % 2 = 1 := by
  unfold assemblySize assemblyBase
  repeat' split
  all_goals omega

/-- The size never decreases as the electorate grows. -/
theorem assemblySize_mono {e e' : Nat} (h : e ≤ e') : assemblySize e ≤ assemblySize e' := by
  unfold assemblySize assemblyBase
  repeat' split
  all_goals omega

/-- Between 30 001 and 39 999 electors n.º 2 adds nothing; the first increment (to 21) is at 40 000, and the size
then grows by 2 every 20 000 electors. -/
theorem assemblySize_steps : assemblySize 39999 = 19 ∧ assemblySize 40000 = 21 ∧ assemblySize 59999 = 21 ∧
    assemblySize 60000 = 23 := by decide

/-! ## Art. 6.º — Impossibilidade de eleição -/

/-- Source: Lei 169/1999 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Size of the comissão administrativa named by the
câmara when no list was presented: 3 below 5 000 electors, 5 at 5 000 or more. -/
def commissionSize (e : Nat) : Nat := if e < 5000 then 3 else 5

/-- Art. 5 and art. 6 draw the 5 000 line on different sides. -/
theorem boundary_5000_mismatch : assemblySize 5000 = 9 ∧ commissionSize 5000 = 5 ∧ assemblySize 5001 = 13 := by
  decide

/-- Source: Lei 169/1999 [corpo] art. 6 n.º 4 (vigor 1900-01-01). The comissão administrativa may not act beyond six
months from its start: last day (as a day number) of its functions. -/
def commissionLimit (start : Date) : Nat := (addMonths start 6).toDays

/-- Source: Lei 169/1999 [corpo] art. 6 n.º 5 (vigor 1900-01-01). The new elections must take place at the latest
70 days before the end of the six-month period, and be marked with the antecedence `antecedence` of the local
electoral law: returns (latest election day, latest marking day). -/
def newElectionDeadlines (start : Date) (antecedence : Nat) : Nat × Nat :=
  (commissionLimit start - 70, commissionLimit start - 70 - antecedence)

/-- Source: LO 1/2001 [anexo] art. 15 n.º 1 (vigor 2011-12-01). Antecedence of at least 80 days for marking (general)
local elections.

The 80 days are those of general elections; art. 228 of the same law cuts them by 25 % (to 60) in
intercalary ones. -/
def generalMarkingAntecedence : Nat := 80

/-- If six months span at least 181 days, marking with 80 days' antecedence leaves at least 31 days after the
commission starts to mark the art. 6 n.º 5 elections. -/
theorem marking_window_nonempty (s L : Nat) (h : s + 181 ≤ L) :
    s + 31 ≤ L - 70 - generalMarkingAntecedence := by
  unfold generalMarkingAntecedence; omega

example : newElectionDeadlines ⟨2025, 1, 10⟩ 80 =
    ((Date.toDays ⟨2025, 7, 10⟩) - 70, (Date.toDays ⟨2025, 7, 10⟩) - 150) := by decide

/-- Source: Lei 169/1999 [corpo] art. 6 n.º 6 (vigor 1900-01-01). When all lists were rejected, the new election
falls in the 30 days immediately after the day the election should have taken place. -/
def rejectedListsElectionOk (scheduledDay electionDay : Nat) : Bool :=
  scheduledDay < electionDay && electionDay ≤ scheduledDay + 30

/-! ## Arts. 7.º, 8.º, 43.º, 44.º, 60.º — Convocação e instalação -/

/-- Who convenes / installs (art. 7 n.º 4, art. 8 n.º 1). -/
inductive Installer
  | cessantPresident
  | commissionPresident
  | bestPlacedCitizen
  deriving DecidableEq, Repr

/-- Source: Lei 169/1999 [corpo] art. 7 n.º 2 (vigor 2002-01-16) and art. 43 n.º 2 (vigor
1900-01-01). The president convened, on the day given, within the days `a … a+5` after the final
count `a`. -/
def convocadoNoPrazo (a : Nat) (presidentConvoked : Option Nat) : Bool :=
  presidentConvoked.any fun p => a ≤ p && p ≤ a + 5

/-- Source: Lei 169/1999 [corpo] art. 7 n.ºs 2 a 4 (vigor 2002-01-16). Lawful convocation of the
assembleia de freguesia on `day`: by the president (of the commission after intercalary elections)
up to `a+5`; by the best-placed citizen of the winning list in `a+6 … a+10`, if the president
(`presidentConvoked`, the day he did) failed to. -/
def parishConvocationOk (afterIntercalary : Bool) (a day : Nat) (who : Installer)
    (presidentConvoked : Option Nat) : Bool :=
  let first := if afterIntercalary then Installer.commissionPresident else Installer.cessantPresident
  (who == first && a ≤ day && day ≤ a + 5) ||
  (who == Installer.bestPlacedCitizen && a + 5 < day && day ≤ a + 10 &&
    !convocadoNoPrazo a presidentConvoked)

/-- Source: Lei 169/1999 [corpo] art. 8 n.º 1 (vigor 2002-01-16). Installation of the new assembleia
de freguesia by the 20th day after the final count, by the cessant president of the assembly or of
the comissão administrativa, «conforme o caso», or, failing him, the best-placed present citizen of
the winning list. -/
def parishInstallationOk (comissaoCessante presidentAvailable : Bool) (who : Installer)
    (a day : Nat) : Bool :=
  let competent := if comissaoCessante then Installer.commissionPresident else .cessantPresident
  day ≤ a + 20 &&
    (if presidentAvailable then who == competent else who == .bestPlacedCitizen)

/-- Source: Lei 169/1999 [corpo] art. 43 n.ºs 2 e 3 (vigor 1900-01-01). Convocation for the (joint
and successive) installation of the municipal organs: cessant assembly president up to `a+5`; the
best-placed citizen of the winning assembly list in `a+6 … a+10`, if the president failed to. -/
def municipalConvocationOk (a day : Nat) (who : Installer)
    (presidentConvoked : Option Nat) : Bool :=
  (who == .cessantPresident && a ≤ day && day ≤ a + 5) ||
  (who == .bestPlacedCitizen && a + 5 < day && day ≤ a + 10 &&
    !convocadoNoPrazo a presidentConvoked)

/-- Source: Lei 169/1999 [corpo] art. 44 n.º 1 (vigor 2002-01-16). Installation of the new
assembleia municipal, with the same installers and last day as art. 8 n.º 1. -/
def municipalAssemblyInstallationOk (comissaoCessante presidentAvailable : Bool) (who : Installer)
    (a day : Nat) : Bool :=
  parishInstallationOk comissaoCessante presidentAvailable who a day

/-- The president may convene on the day of the count; the citizen only if he did not convene by
`a+5`. -/
example : parishConvocationOk false 100 100 .cessantPresident none = true ∧
    parishConvocationOk false 100 107 .bestPlacedCitizen (some 103) = false ∧
    parishConvocationOk false 100 107 .bestPlacedCitizen none = true ∧
    municipalConvocationOk 100 107 .bestPlacedCitizen (some 100) = false ∧
    municipalConvocationOk 100 107 .bestPlacedCitizen (some 108) = true := by
  decide

/-- With a comissão administrativa ceasing, its president installs, and not the assembly's. -/
example : parishInstallationOk true true .cessantPresident 100 110 = false ∧
    parishInstallationOk false true .commissionPresident 100 110 = false ∧
    municipalAssemblyInstallationOk true true .commissionPresident 100 110 = true := by
  decide

/-- Source: Lei 169/1999 [corpo] art. 60 n.º 1 (vigor 2002-01-16). Installation of the câmara municipal within 20
days of the final count, by the cessant assembly president or, failing him, the best-placed present citizen of the
winning assembly list. -/
def councilInstallationOk (presidentAvailable : Bool) (who : Installer) (a day : Nat) : Bool :=
  day ≤ a + 20 && (if presidentAvailable then who == .cessantPresident else who == .bestPlacedCitizen)

/-- Even the fallback convocation leaves at least 10 days before the installation deadline. -/
theorem fallback_convocation_before_installation (b : Bool) (a day : Nat) (w : Installer)
    (p : Option Nat) (h : parishConvocationOk b a day w p = true) : day + 10 ≤ a + 20 := by
  simp only [parishConvocationOk, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  rcases h with ⟨⟨_, _⟩, _⟩ | ⟨⟨⟨_, _⟩, _⟩, _⟩ <;> omega

/-! ## Arts. 25.º, 61.º — Primeira reunião -/

/-- Source: Lei 169/1999 [corpo] art. 25 (vigor 1900-01-01). First meeting of the junta within the 5 days after its
constitution `c`, convened by the president at least 2 days in advance. -/
def parishFirstMeetingOk (c conv meeting : Nat) : Bool :=
  c < meeting && meeting ≤ c + 5 && conv + 2 ≤ meeting

/-- Source: Lei 169/1999 [corpo] art. 61 (vigor 1900-01-01). Same rule for the câmara municipal. -/
def councilFirstMeetingOk (c conv meeting : Nat) : Bool :=
  c < meeting && meeting ≤ c + 5 && conv + 2 ≤ meeting

/-- A lawful first meeting is possible iff the convocation is made by the 3rd day after constitution. -/
theorem first_meeting_feasible_iff (c conv : Nat) :
    (∃ m, parishFirstMeetingOk c conv m = true) ↔ conv ≤ c + 3 := by
  unfold parishFirstMeetingOk
  constructor
  · rintro ⟨m, hm⟩; simp at hm; omega
  · intro h; exact ⟨max (c + 1) (conv + 2), by simp; omega⟩

/-! ## Arts. 10.º, 46.º — Mesa da assembleia -/

/-- Who presides, given presence of the president, 1st and 2nd secretaries (art. 10 n.º 3). -/
inductive Presiding
  | president
  | firstSecretary
  | secondSecretary
  | elected
  /-- The three absent and the regimento provides otherwise: whoever it says. -/
  | regimento
  deriving DecidableEq, Repr

/-- Source: Lei 169/1999 [corpo] art. 10 n.º 2 (vigor 2002-01-16). Members of the mesa of the assembleia de
freguesia may be removed at any time by a majority of the legal number of members. -/
def parishMesaRemoval (votesFor legalMembers : Nat) : Bool := legalMembers < 2 * votesFor

/-- Members of the mesa absent, out of the three of n.º 1. -/
def mesaAbsent (pres first second : Bool) : Nat :=
  (if pres then 0 else 1) + (if first then 0 else 1) + (if second then 0 else 1)

/-- Source: Lei 169/1999 [corpo] art. 10 n.ºs 3 e 4 (vigor 2002-01-16). Who presides the meeting:
the president, else the 1st secretary, else the 2nd; with the three absent, a member elected under
n.º 4, unless the regimento provides otherwise. -/
def parishPresiding (pres first second regimentoOtherwise : Bool) : Presiding :=
  if pres then .president
  else if first then .firstSecretary
  else if second then .secondSecretary
  else if regimentoOtherwise then .regimento else .elected

/-- Source: Lei 169/1999 [corpo] art. 10 n.º 4 (vigor 2002-01-16). Members the assembly elects by
secret vote to complete the mesa: the absent ones, when they are at least two and the regimento does
not provide otherwise. -/
def parishMesaToElect (pres first second regimentoOtherwise : Bool) : Nat :=
  if 2 ≤ mesaAbsent pres first second && !regimentoOtherwise then mesaAbsent pres first second
  else 0

/-- Source: Lei 169/1999 [corpo] art. 46 n.º 2 (vigor 2002-01-16). Removal of members of the mesa of the assembleia
municipal by a majority of the legal number of members. -/
def municipalMesaRemoval (votesFor legalMembers : Nat) : Bool := legalMembers < 2 * votesFor

/-- Source: Lei 169/1999 [corpo] art. 46 n.ºs 3 e 4 (vigor 2002-01-16). Same chain as art. 10 n.º 3
for the assembleia municipal (n.º 1 adds that the mesa itself is elected by secret ballot). -/
def municipalPresiding (pres first second regimentoOtherwise : Bool) : Presiding :=
  parishPresiding pres first second regimentoOtherwise

/-- Source: Lei 169/1999 [corpo] art. 46 n.º 4 (vigor 2002-01-16). Same ad hoc election as art. 10
n.º 4 for the assembleia municipal. -/
def municipalMesaToElect (pres first second regimentoOtherwise : Bool) : Nat :=
  parishMesaToElect pres first second regimentoOtherwise

/-- An elected member presides only when the three are absent and the regimento is silent. -/
theorem elected_presides_iff (p f s r : Bool) :
    parishPresiding p f s r = .elected ↔ p = false ∧ f = false ∧ s = false ∧ r = false := by
  revert p f s r
  decide

/-- With a single absence nobody is elected. -/
theorem one_absence_no_election (p f s r : Bool) (h : mesaAbsent p f s ≤ 1) :
    parishMesaToElect p f s r = 0 := by
  unfold parishMesaToElect
  have : ¬ 2 ≤ mesaAbsent p f s := by omega
  simp [this]

/-- President present and both secretaries absent; only the 1st secretary present; the three
absent; the same with a regimento that provides otherwise. -/
example : parishPresiding true false false false = .president ∧
    parishMesaToElect true false false false = 2 ∧
    municipalPresiding false true false false = .firstSecretary ∧
    municipalMesaToElect false true false false = 2 ∧
    parishPresiding false false false false = .elected ∧
    parishMesaToElect false false false false = 3 ∧
    parishPresiding false false false true = .regimento ∧
    parishMesaToElect false false false true = 0 := by
  decide

/-! ## Arts. 11.º, 29.º, 47.º, 59.º — Alteração da composição, eleições intercalares -/

/-- Generic trigger: substitution exhausted and the members in office are not a majority of the legal number. -/
def noMajorityInOffice (exhausted : Bool) (inOffice legal : Nat) : Bool := exhausted && 2 * inOffice ≤ legal

/-- Source: Lei 169/1999 [corpo] art. 11 n.º 2 (vigor 2011-12-01) and art. 99-A (vigor 2002-01-16).
Parish assembly: intercalary elections when substitution (art. 79) is exhausted and a majority of
the legal number is not in office; Government marks within 30 days of the communication `comm`, and
(n.º 3) elections fall 40–60 days after marking. -/
def parishAssemblyIntercalaryOk (C : Cal) (exhausted : Bool)
    (inOffice legal comm marking election : Nat) : Bool :=
  noMajorityInOffice exhausted inOffice legal &&
    comm ≤ marking && marking ≤ fimPrazo C comm 30 &&
    marking + 40 ≤ election && election ≤ marking + 60

/-- Source: Lei 169/1999 [corpo] art. 47 n.º 2 (vigor 2011-12-01) and art. 99-A (vigor 2002-01-16).
Same rule for the assembleia municipal (n.º 3: 40–60 days after marking). -/
def municipalAssemblyIntercalaryOk (C : Cal) (exhausted : Bool)
    (inOffice legal comm marking election : Nat) : Bool :=
  noMajorityInOffice exhausted inOffice legal &&
    comm ≤ marking && marking ≤ fimPrazo C comm 30 &&
    marking + 40 ≤ election && election ≤ marking + 60

/-- Source: Lei 169/1999 [corpo] art. 29 n.º 2 (vigor 1900-01-01) and art. 99-A (vigor 2002-01-16).
Vacancy of the junta presidency definitively impossible to fill: the assembly president communicates
within 8 days (n.º 3), the câmara marks new assembly elections within 30 days, held 40–60 days after
marking (art. 11 n.º 3). Days from the impossibility `i`. -/
def parishExecutiveElectionOk (C : Cal) (i comm marking election : Nat) : Bool :=
  i ≤ comm && comm ≤ fimPrazo C i 8 && comm ≤ marking && marking ≤ fimPrazo C comm 30 &&
    marking + 40 ≤ election && election ≤ marking + 60

/-- Source: Lei 169/1999 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Vacancies in the junta: the presidency is filled
under art. 79, a vogal by new election in the assembly. -/
inductive JuntaVacancyRoute
  | art79Succession
  | assemblyElection
  deriving DecidableEq, Repr

/-- Source: Lei 169/1999 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Route for filling a vacancy in the junta. -/
def juntaVacancyRoute (isPresident : Bool) : JuntaVacancyRoute :=
  if isPresident then .art79Succession else .assemblyElection

/-- The art. 29 chain never ends before 40 days after the impossibility is verified, and ends at
most 60 days after the last day to mark the elections. -/
theorem parish_executive_chain_bounds (C : Cal) (i c m e : Nat)
    (h : parishExecutiveElectionOk C i c m e = true) :
    i + 40 ≤ e ∧ e ≤ fimPrazo C (fimPrazo C i 8) 30 + 60 := by
  simp only [parishExecutiveElectionOk, Bool.and_eq_true, decide_eq_true_eq] at h
  have hr : fimPrazo C c 30 ≤ fimPrazo C (fimPrazo C i 8) 30 := roll_mono C.opn (by omega)
  omega

/-- If the services are open on the last day of both periods, the chain takes at most 98 days. -/
theorem parish_executive_chain_le_98 (C : Cal) (i c m e : Nat)
    (h : parishExecutiveElectionOk C i c m e = true) (h8 : C.opn (i + 8) = true)
    (h38 : C.opn (i + 8 + 30) = true) : e ≤ i + 98 := by
  have hb := (parish_executive_chain_bounds C i c m e h).2
  simp only [fimPrazo, roll_self _ _ h8, roll_self _ _ h38] at hb
  omega

/-- Art. 59 n.º 6: interim management of the câmara during the transition. -/
inductive Interim
  | automaticCommission
  | appointedCommission
  | none
  deriving DecidableEq, Repr

/-- Source: Lei 169/1999 [corpo] art. 59 n.º 2 (vigor 2011-12-01). Intercalary council elections: substitution
exhausted and no majority of the legal number in office (n.º 2), or the presidency definitively vacant regardless
of the number in office (n.º 3); n.º 4: held 40–60 days after marking (no deadline for the marking itself). -/
def councilIntercalaryOk (exhausted presidencyVacant : Bool) (inOffice legal marking election : Nat) : Bool :=
  (noMajorityInOffice exhausted inOffice legal || presidencyVacant) &&
    marking + 40 ≤ election && election ≤ marking + 60

/-- Source: Lei 169/1999 [corpo] art. 59 n.º 6 (vigor 2011-12-01). Interim body: the remaining members, if at least
three, form automatically a commission (a) until the Government appoints the 5-member commission (b). -/
def councilInterim (inOffice : Nat) (commissionAppointed : Bool) : Interim :=
  if commissionAppointed then .appointedCommission
  else if 3 ≤ inOffice then .automaticCommission else .none

/-- Source: Lei 169/1999 [corpo] art. 59 n.º 7 (vigor 2011-12-01). Seats of the 5-member commission of n.º 6 b) per
party, by D'Hondt on the votes `v` of the `n` lists of the cessant council's election. -/
def commissionSeats (v : Nat → Nat) (n : Nat) : Nat → Nat := Law.Eleicoes.Hondt.hondt v n 5

/-- The commission always has exactly 5 members. -/
theorem commissionSeats_total (v : Nat → Nat) {n : Nat} (hn : 0 < n) :
    Law.Eleicoes.Hondt.sumTo (commissionSeats v n) n = 5 :=
  Law.Eleicoes.Hondt.hondt_sum v hn 5

theorem sumTo_pos_exists {s : Nat → Nat} (n : Nat) (h : 0 < Law.Eleicoes.Hondt.sumTo s n) :
    ∃ j, j < n ∧ 0 < s j := by
  induction n with
  | zero => simp [Law.Eleicoes.Hondt.sumTo] at h
  | succ k ih =>
    have h' : 0 < Law.Eleicoes.Hondt.sumTo s k + s k := h
    by_cases hs : 0 < s k
    · exact ⟨k, Nat.lt_succ_self k, hs⟩
    · obtain ⟨j, hj, hj'⟩ := ih (by omega)
      exact ⟨j, Nat.lt_succ_of_lt hj, hj'⟩

/-- The strictly most voted party, which indicates the commission president, always holds a seat in it. -/
theorem most_voted_gets_commission_seat (v : Nat → Nat) {n i : Nat} (hi : i < n)
    (hmax : ∀ j, j < n → j ≠ i → v j < v i) : 0 < commissionSeats v n i := by
  have hn : 0 < n := by omega
  have hs := Law.Eleicoes.Hondt.hondt_maxmin v n 5
  have hsum := commissionSeats_total v hn
  apply Nat.pos_of_ne_zero
  intro h0
  have hpositiva : 0 < Law.Eleicoes.Hondt.sumTo (commissionSeats v n) n := by omega
  obtain ⟨j, hj, hpos⟩ := sumTo_pos_exists n hpositiva
  have hji : j ≠ i := by intro e; subst e; omega
  have key := hs j hj i hi
  unfold commissionSeats at h0 hpos
  rw [h0] at key
  have : v i ≤ v i * Law.Eleicoes.Hondt.hondt v n 5 j := Nat.le_mul_of_pos_right _ hpos
  have := hmax j hj hji
  omega

/-! ## Art. 57.º — Composição da câmara municipal -/

/-- Municipality kind for art. 57 n.º 2. -/
inductive Municipality
  | lisboa
  | porto
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 169/1999 [corpo] art. 57 n.º 2 (vigor 1900-01-01). Number of vereadores besides the president:
16 Lisboa, 12 Porto, 10 with ≥ 100 000 electors, 8 with > 50 000 and < 100 000, 6 with > 10 000 and ≤ 50 000,
4 with ≤ 10 000. -/
def vereadores : Municipality → Nat → Nat
  | .lisboa, _ => 16
  | .porto, _ => 12
  | .other, e => if 100000 ≤ e then 10 else if 50000 < e then 8 else if 10000 < e then 6 else 4

/-- Source: Lei 169/1999 [corpo] art. 57 n.º 1 (vigor 1900-01-01). Council size: the president (head of the most
voted list) plus the vereadores. -/
def councilSize (m : Municipality) (e : Nat) : Nat := 1 + vereadores m e

/-- Alíneas c)–f) as written cover every electorate exactly once (no gap, no overlap). -/
theorem tiers_partition (e : Nat) :
    [decide (100000 ≤ e), decide (50000 < e ∧ e < 100000), decide (10000 < e ∧ e ≤ 50000),
      decide (e ≤ 10000)].count true = 1 := by
  by_cases h1 : 100000 ≤ e <;> by_cases h2 : 50000 < e <;> by_cases h3 : 10000 < e <;>
    simp_all <;> omega

/-- Every câmara has an odd number of members, and the ordinary scale is monotone. -/
theorem councilSize_odd (m : Municipality) (e : Nat) : councilSize m e % 2 = 1 := by
  cases m <;> simp [councilSize, vereadores] <;> repeat' split
  all_goals omega

theorem council_other_mono {e e' : Nat} (h : e ≤ e') : councilSize .other e ≤ councilSize .other e' := by
  simp [councilSize, vereadores]; repeat' split
  all_goals omega

/-- In a 5-member câmara the n.º 2 trigger of art. 59 leaves at most 2 members, so n.º 6 a) cannot apply. -/
theorem five_member_council_no_auto_commission (inOffice : Nat) (e : Nat) (he : e ≤ 10000)
    (h : noMajorityInOffice true inOffice (councilSize .other e) = true) :
    councilInterim inOffice false = .none := by
  simp [noMajorityInOffice, councilSize, vereadores] at h
  have : ¬ 100000 ≤ e := by omega
  have : ¬ 50000 < e := by omega
  have : ¬ 10000 < e := by omega
  simp_all [councilInterim]; omega

/-! ## Art. 27.º — Tempo inteiro e meio tempo -/

/-- A freguesia for art. 27: electors (roll of n.º 7) and area in hectares. -/
structure Parish where
  electors : Nat
  areaHa : Nat
  deriving Repr

/-- "mais de 7000 eleitores e de 100 km2 de área". -/
def Parish.largeRural (p : Parish) : Bool := 7000 < p.electors && 10000 < p.areaHa

/-- Source: Lei 169/1999 [corpo] art. 27 n.º 2 (vigor 2021-10-21). President may be full-time without the budget
condition: > 10 000 electors, or > 7 000 electors and > 100 km². (n.º 1: half-time is always allowed.) -/
def fullTimeByRight (p : Parish) : Bool := 10000 < p.electors || p.largeRural

/-- Source: Lei 169/1999 [corpo] art. 27 n.º 3 (vigor 2021-10-21). Budget condition: supported by the budget and the
annual cost of the remuneration not above 12 % of the total revenue of the previous year's conta de gerência nor of
the amount in the budget in force. -/
def budgetOk (supported : Bool) (annualCost receitaPrev orcamento : Cents) : Bool :=
  supported && 100 * annualCost ≤ 12 * receitaPrev && 100 * annualCost ≤ 12 * orcamento

/-- Source: Lei 169/1999 [corpo] art. 27 n.º 3 b) (vigor 2021-10-21). Full-time president: by right (n.º 2) or, in
freguesias with up to 10 000 electors, if the budget condition holds (also the route of n.º 6). -/
def fullTimePresident (p : Parish) (budget : Bool) : Bool :=
  fullTimeByRight p || (p.electors ≤ 10000 && budget)

/-- Source: Lei 169/1999 [corpo] art. 27 n.º 3 d) (vigor 2021-10-21). Full-time vogais besides the president under the
budget condition, reading c) and d) as alternatives (maximum): two if > 20 000 electors; one if 10 000 < E ≤ 20 000 or
> 7 000 electors and > 100 km² (c)). -/
def extraVogaisMax (p : Parish) (budget : Bool) : Nat :=
  if !budget then 0
  else if 20000 < p.electors then 2
  else if (10000 < p.electors && p.electors ≤ 20000) || p.largeRural then 1 else 0

/-- Source: Lei 169/1999 [corpo] art. 27 n.º 3 c) (vigor 2021-10-21). Alternative reading: c) and d) add up ("mais um"
+ "mais dois"). -/
def extraVogaisCumulative (p : Parish) (budget : Bool) : Nat :=
  if !budget then 0
  else (if (10000 < p.electors && p.electors ≤ 20000) || p.largeRural then 1 else 0) +
    (if 20000 < p.electors then 2 else 0)

/-- The two readings differ exactly for freguesias with > 20 000 electors and > 100 km². -/
theorem vogais_readings_differ_iff (p : Parish) :
    extraVogaisMax p true ≠ extraVogaisCumulative p true ↔ 20000 < p.electors ∧ 10000 < p.areaHa := by
  simp [extraVogaisMax, extraVogaisCumulative, Parish.largeRural]
  repeat' split
  all_goals omega

/-- Every president may be full-time when the budget condition holds (n.ºs 2 and 3 b) together cover all). -/
theorem fullTime_with_budget (p : Parish) : fullTimePresident p true = true := by
  simp [fullTimePresident, fullTimeByRight]; omega

/-- Source: Lei 169/1999 [corpo] art. 27 n.º 4 (vigor 2021-10-21). Full-time posts may be split into half-times:
half-time slots available for `fullTimes` full-time posts (n.º 5: a full-time entitlement also allows half-time). -/
def halfTimeSlots (fullTimes : Nat) : Nat := 2 * fullTimes

/-- Source: Lei 169/1999 [corpo] art. 27 n.º 8 (vigor 2021-10-21). Base remuneration of a half-time junta president:
half of the corresponding escalão of Lei 11/96 art. 5 n.º 1 (parameter). -/
def halfTimeBase (escalao : Cents) : Cents := escalao / 2

/-! ## Art. 75.º — Mandato -/

/-- Source: Lei 169/1999 [corpo] art. 75 n.º 2 (vigor 2002-01-16). The mandate lasts four years: end year. -/
def mandateEndYear (startYear : Nat) : Nat := startYear + 4

/-- Source: Lei 169/1999 [corpo] art. 75 n.º 3 (vigor 2002-01-16). A vogal of the junta who leaves the executive
regains the seat in the assembleia de freguesia. -/
def regainsAssemblySeat (wasAssemblyMember leftExecutive : Bool) : Bool := wasAssemblyMember && leftExecutive

/-- Source: Lei 169/1999 [corpo] art. 11 n.º 4 (vigor 2011-12-01). An organ elected in intercalary elections only
completes the mandate of the previous one (same for art. 47 n.º 4, art. 59 n.º 5): its mandate ends when the
original would, and so lasts less than four years whenever elected after the original start. -/
def intercalaryMandateEnd (originalStartYear _intercalaryYear : Nat) : Nat := mandateEndYear originalStartYear

theorem intercalary_shorter (s y : Nat) (h : s < y) : intercalaryMandateEnd s y < y + 4 := by
  simp [intercalaryMandateEnd, mandateEndYear]; omega

/-! ## Arts. 76.º–78.º — Renúncia, suspensão, ausência -/

/-- Source: Lei 169/1999 [corpo] art. 76 n.ºs 5 a 7 (vigor 1900-01-01) and art. 99-A (vigor
2002-01-16). On day `hoje`, absence from the installation act (day `act`) is renúncia: if justified
in writing within the 30 days, only once the organ refused it (`decision`: day, accepted); if not,
once the 30 days are over.

A justification given before the act counts too: n.º 5 only fixes its last day. One dated after
`hoje` does not exist yet (`future_justification_ignored`). n.º 6: same for a convened substitute
absent from the act of taking office. -/
def absenceIsRenuncia (C : Cal) (act : Nat) (absent : Bool) (hoje : Nat)
    (justifiedOnDay : Option Nat) (decision : Option (Nat × Bool)) : Bool :=
  absent && match justifiedOnDay.filter (· ≤ fimPrazo C act 30) with
    | some d => decision.any fun (dia, aceite) => !aceite && d ≤ dia && dia ≤ hoje
    | none => fimPrazo C act 30 < hoje

/-- A justification dated after `hoje` changes nothing. -/
theorem future_justification_ignored (C : Cal) (act hoje d : Nat) (absent : Bool)
    (decision : Option (Nat × Bool)) (h : hoje < d) :
    absenceIsRenuncia C act absent hoje (some d) decision =
      absenceIsRenuncia C act absent hoje none decision := by
  by_cases hd : d ≤ fimPrazo C act 30
  · have hf : ¬ fimPrazo C act 30 < hoje := by omega
    cases decision with
    | none => simp [absenceIsRenuncia, Option.filter, hd, hf]
    | some x =>
      simp [absenceIsRenuncia, Option.filter, hd, hf]
      intros
      omega
  · simp [absenceIsRenuncia, Option.filter, hd]

/-- Act on 5 January 2026, so the 30 days end on 4 February. With nothing handed in: on the day of
the act, on the last day, on the next one. -/
example : [Date.toDays ⟨2026, 1, 5⟩, Date.toDays ⟨2026, 2, 4⟩, Date.toDays ⟨2026, 2, 5⟩].map
    (fun hoje => absenceIsRenuncia calendario (Date.toDays ⟨2026, 1, 5⟩) true hoje none none) =
      [false, false, true] := by
  decide +kernel

/-- On 1 March: justified on 20 January and undecided, refused, accepted, refused only on 10 March;
justified late, on 5 February. -/
example : [(Date.toDays ⟨2026, 1, 20⟩, none),
      (Date.toDays ⟨2026, 1, 20⟩, some (Date.toDays ⟨2026, 2, 10⟩, false)),
      (Date.toDays ⟨2026, 1, 20⟩, some (Date.toDays ⟨2026, 2, 10⟩, true)),
      (Date.toDays ⟨2026, 1, 20⟩, some (Date.toDays ⟨2026, 3, 10⟩, false)),
      (Date.toDays ⟨2026, 2, 5⟩, none)].map (fun (d, decision) =>
        absenceIsRenuncia calendario (Date.toDays ⟨2026, 1, 5⟩) true (Date.toDays ⟨2026, 3, 1⟩)
          (some d) decision) = [false, true, false, false, true] := by
  decide +kernel

/-- Source: Lei 169/1999 [corpo] art. 76 n.º 4 (vigor 1900-01-01). The substitute is convened between the
communication of the renúncia and the next meeting; immediate substitution when the renúncia is handed in at the
installation act or a meeting with the substitute present and the substitute does not refuse in writing. -/
def substitutionImmediate (handedAtActOrMeeting substitutePresent refusedInWriting : Bool) : Bool :=
  handedAtActOrMeeting && substitutePresent && !refusedInWriting

/-- Source: Lei 169/1999 [corpo] art. 76 n.º 4 (vigor 1900-01-01). Convocation of the substitute in time. -/
def substituteConvocationOk (communication convocation nextMeeting : Nat) : Bool :=
  communication ≤ convocation && convocation ≤ nextMeeting

/-- Source: Lei 169/1999 [corpo] art. 77 n.º 4 (vigor 1900-01-01). Last day to declare the will to
resume functions: the first working day after the day `termo` on which the 365 days end. -/
def limiteRetoma (C : Cal) (termo : Nat) : Nat := roll C.biz (termo + 1)

/-- Source: Lei 169/1999 [corpo] art. 77 n.º 4 (vigor 1900-01-01). On day `hoje`, a suspension of
`cumulativeDays` days so far is renúncia: more than 365, `limiteRetoma` over and no written
declaration (day `declaredOn`) by it.

A declaration before that day counts too: who acts earlier is never worse off. -/
def suspensionIsRenuncia (C : Cal) (cumulativeDays termo hoje : Nat)
    (declaredOn : Option Nat) : Bool :=
  365 < cumulativeDays && limiteRetoma C termo < hoje &&
    !(declaredOn.any (· ≤ limiteRetoma C termo))

/-- There is no renúncia while the day to declare is not over. -/
theorem no_renuncia_before_limite_retoma (C : Cal) (days termo hoje : Nat) (declaredOn : Option Nat)
    (h : hoje ≤ limiteRetoma C termo) :
    suspensionIsRenuncia C days termo hoje declaredOn = false := by
  simp [suspensionIsRenuncia, Nat.not_lt.mpr h]

/-- The 365 days end on Friday, 6 March 2026: nothing on Saturday or Monday; renúncia on Tuesday
without a declaration, and not with one made on Monday. -/
example : [(Date.toDays ⟨2026, 3, 7⟩, 366, none), (Date.toDays ⟨2026, 3, 9⟩, 368, none),
      (Date.toDays ⟨2026, 3, 10⟩, 369, none),
      (Date.toDays ⟨2026, 3, 10⟩, 369, some (Date.toDays ⟨2026, 3, 9⟩))].map
    (fun (hoje, days, declared) => suspensionIsRenuncia calendario days
      (Date.toDays ⟨2026, 3, 6⟩) hoje declared) = [false, false, true, false] := by
  decide +kernel

/-- Source: Lei 169/1999 [corpo] art. 77 n.º 5 (vigor 1900-01-01). The plenário may alter the suspension period on a
reasoned request only up to the 365-day limit (cumulative). -/
def suspensionAlterationOk (reasoned : Bool) (alreadyUsed newPeriod : Nat) : Bool :=
  reasoned && alreadyUsed + newPeriod ≤ 365

/-- Source: Lei 169/1999 [corpo] art. 77 n.º 3 (vigor 1900-01-01). Suspension motives "designadamente": proven
illness, parental rights, absence from the area for more than 30 days, or another motive judged valid. -/
def suspensionMotive (illness parental : Bool) (absenceDays : Nat) (otherValid : Bool) : Bool :=
  illness || parental || 30 < absenceDays || otherValid

/-- Source: Lei 169/1999 [corpo] art. 78 n.º 1 (vigor 1900-01-01). Absence of up to 30 days: replacement by simple
written communication to the president stating start and end (n.º 2). -/
def shortAbsenceSubstitution (absenceDays : Nat) (writtenWithDates : Bool) : Bool :=
  absenceDays ≤ 30 && writtenWithDates

/-- Art. 77 n.º 3 c) and art. 78 split absences at 30 days with neither gap nor overlap. -/
theorem absence_regimes_partition (d : Nat) :
    (suspensionMotive false false d false = true) ≠ (shortAbsenceSubstitution d true = true) := by
  simp [suspensionMotive, shortAbsenceSubstitution]; omega

/-! ## Art. 102.º — Entrada em vigor -/

/-- Source: Lei 169/1999 [corpo] art. 102 (vigor 1900-01-01). Entry into force 30 days after publication
(DR 1999-09-18). -/
def entryIntoForce : Date := Date.addDays ⟨1999, 9, 18⟩ 30

theorem entryIntoForce_eq : entryIntoForce = ⟨1999, 10, 18⟩ := by decide

end Law.Acts.Lei_169_1999.P007
