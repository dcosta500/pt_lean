import Law.Common
import Law.Majorias.Votes
import Law.Prazos.Counting

/-!
# Lei 75/2013 (regime jurídico das autarquias locais), decreto arts. 2 – 3 and anexo I arts. 9 – 29 (selected)

## Articles formalized
* decreto art. 2 (succession of the comunidades intermunicipais: extinction, merger, split, exit; 90-day statute
  deadline; n.º 8 waiver of the art. 65 n.º 2 abandonment penalty within 6 months).
* decreto art. 3 n.º 2 (arts. 23–30 of Lei 45/2008 and 23–28 of Lei 46/2008 survive until 2013-12-31).
* anexo arts. 9 (assembleia de freguesia: authorisation of immovables above the junta limit, 5-day written
  information, proposals it cannot amend), 11 (four ordinary sessions, months, 8-day notice, accounts/budget
  sessions), 12 (extraordinary sessions: who may request, citizen thresholds, 5-day / 3–10-day deadlines),
  13 (mesa: 5-day absence justification, appeal), 16 (junta: immovables limit 220/300/400 × RMMG, art. 16 d)
  sale above it), 18 (presidente da junta: 30/10/20-day deadlines, delegable alíneas), 21 (3-day notice of change of
  meeting day), 22 (extraordinary junta meetings), 25 (assembleia municipal: 1000 × RMMG authorisation, 5-day
  information, unamendable proposals, three credit offers, ≤ 2 convocations a year, ≤ 1 censure per mandate),
  27 (five municipal ordinary sessions), 28 (municipal extraordinary sessions: 1/3 of members, 5 % of electors
  capped at 2500), 29 (municipal mesa: 5-day justification, appeal).

## Modelling choices and readings
* General rule, [anexo] art. 137: «Salvo disposição em contrário, os prazos previstos na presente
  lei são contínuos.» So Saturdays, Sundays and holidays count, which departs from DL 4/2015 [anexo]
  (CPA) art. 87 c). The rest of the CPA applies to local authorities (art. 2 n.ºs 1 and 4 b)): the
  day of the event is not counted (87 b)), and an end on a day on which the service is closed moves
  to the next working day (87 f)).
* `fimPrazo` moves the end of what a service or organ files, sends or decides: the statutes of
  decreto art. 2 n.º 6, the justification of 13 n.º 2 and 29 n.º 2, the duties of 18 n.º 1, and the
  five days to convene a session by edital and letter (12 n.º 2, 28 n.º 2).
* The abandonment of decreto art. 2 n.º 8 is a deliberation of an organ (art. 65 n.º 1), so the end
  of its six months moves too (`inExitWindow`). Months and years end on the corresponding day
  (`addMonths`). The three years of art. 65 n.º 2 are how long leaving has a cost, and do not move.
* Holding a meeting (12 n.º 3, 22 n.º 2, 28 n.º 3) is not an act before a service, and the law fixes
  the days on which it may be held: those ends are not moved.
* "Com a antecedência de cinco dias" (9, 11, 21, 22, 25, 27) is `sent + 5 ≤ start`, in running days.
  It has no end to move, since it is counted back from the meeting.
* Money is in cents; the RMMG is a parameter. "Superior a" a limit means strictly greater.
* Art. 12 n.º 1 c): "aquele número de cidadãos eleitores" is read as the number of electors registered in the
  freguesia. The other reading (the product `30 × members`) would make the 50× branch apply only above 166
  members; it does not change the finding below (which lives in the 7-member bracket).
* The number of members of the assembleia de freguesia is taken from Lei 169/1999 art. 5, and the plenário
  replacing it for ≤ 150 electors from Lei 169/1999 art. 21 n.º 1 (both read from the DB, both defined locally).
* Arts. 11 n.º 2 and 27 n.º 2 «salvo o disposto no artigo 61.º»: art. 61 speaks only of «A aprovação
  das opções do plano e da proposta de orçamento», so it is an input of the budget sessions
  (`anoArt61`, the year of the budget) and not of the accounts. The approval may then come in any
  session «até ao final do mês de abril do referido ano» (`fimArt61`). The end passes when 30 April
  is a day on which the service is closed: in 2028 it is a Sunday, 1 May is a holiday, and a session
  of 2 May is accepted. The other reading: art. 61 fixes the days on which a meeting may be held, as
  in 12 n.º 3, and the end does not pass. The condition that the session is of the «órgão
  deliberativo que resultar do ato eleitoral» is not modelled.
* Art. 25 n.º 1 i) «sem prejuízo do disposto no n.º 2 do artigo 33.º», the special legislation on
  artistic goods, is not modelled. An artistic immovable needs the authorisation to be sold or
  encumbered even in hasta pública: the exception of art. 33 n.º 1 h) is read as lifting only the
  limit of value. The other reading: it lifts both.
* Arts. 13 n.º 2 and 29 n.º 2: whoever asks for the justification before the session is in time. The
  other reading: the request only exists after the absence «se tenha verificado».
* Judgement facts ("justo impedimento", "circunstâncias excecionais") are Bool inputs.

## Findings
* `juntaLimitFactor_eq_none_iff`: art. 16 n.º 1 c) provides for freguesias «com mais de 5000
  eleitores e menos de 20 000 eleitores» and «com mais de 20 000 eleitores», and does not name
  exactly 20 000. The finding is only this slip in the limit of the bracket. It does not claim that
  such a freguesia has no limit for the junta, nor that it lacks a value above which the assembleia
  must authorise (art. 9 n.º 1 e)): Lei 169/1999 art. 5 n.º 1 puts 20 000 in the lower bracket
  («igual ou inferior a 20000 e superior a 5000») and serves as the criterion.
* `citizen_request_unreachable` (art. 12 n.º 1 c)): with 7 members (≤ 1000 electors, Lei 169/1999 art. 5) the
  citizens' route needs 30 × 7 = 210 electors; in freguesias with 151 – 209 electors (above the plenário threshold
  of Lei 169/1999 art. 21) this exceeds the whole electorate, so the citizens' right to force an extraordinary
  session can never be exercised there.

## Other theorems
* `freguesia_citizen_cliff`: 270 citizens suffice at 5000 electors, 650 are needed at 5001.
* `extra_session_window` (arts. 12, 28): the session falls from 3 days after the request to 10 days
  after the end of the period to convene it.
* `junta_extra_convocation_by_day3` (art. 22): to meet within 8 days with 5 days' notice the president must
  convene by day 3 after receipt.
* `municipal_cap_binding_iff`: the 2500 cap of art. 28 n.º 1 c) binds iff electors > 50 000.
* `art16d_twoThirds_reuse`: art. 16 d) majority equals `Law.Majorias.Votes.twoThirdsEff`.

## Left out
* Pure lists of competences (art. 9 n.º 1 – 2 except e), 13 n.º 1, 16 n.º 1 except c) – d), 18 n.º 1 – 3 except
  the deadlines and n.º 4, 25 n.º 1 – 2 except i) and c), 29 n.º 1) are organisational; they are not encoded as
  separate rules beyond the delegability table of art. 18 n.º 4.
* Art. 3 n.º 1, 3 (revocations, survival of earlier transfers) carry no computable condition; art. 3 n.º 2 is spent
  since 2013-12-31. Art. 2 n.º 8 refers to a 6-month window after entry into force (spent, encoded anyway).
-/

namespace Law.Acts.Lei_75_2013.P019

open Law
open Law.Prazos (Cal D addMonths roll pt)

/-! ## Counting of periods -/

/-- Source: Lei 75/2013 [anexo] art. 137 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b) and f).
Last day of a period of `dias` running days from day `inicio`, for an act of a service or organ. -/
def fimPrazo (C : Cal) (inicio dias : Nat) : Nat := roll C.opn (inicio + dias)

/-! ## Decreto art. 2: succession of the CIM -/

/-- Source: Lei 75/2013 [decreto] art. 2 n.º 1 (vigor 1900-01-01). What happens to an existing CIM when the areas
of anexo II change (n.º 1 – 5). -/
inductive CimChange where
  | unchanged            -- n.º 1: keeps area and name
  | allAbsorbed          -- n.º 2: all municipalities now in other CIMs
  | merged               -- n.º 3: several CIM areas in a single area
  | divided (parts : Nat) -- n.º 4: area divided into `parts` areas
  | municipalityLeft     -- n.º 5: some municipalities no longer covered
  deriving DecidableEq, Repr

/-- Source: Lei 75/2013 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Effect on the existing CIM: is it extinguished
(n.º 2), merged into a new one (n.º 3), split into how many successors (n.º 4), or does it survive (n.º 1, 5). -/
def successors : CimChange → Nat
  | .unchanged => 1
  | .allAbsorbed => 0
  | .merged => 1
  | .divided k => k
  | .municipalityLeft => 1

/-- Source: Lei 75/2013 [decreto] art. 2 n.º 6 and [anexo] art. 137 (vigor 1900-01-01). New CIMs
approve, and altered CIMs revise, their statutes within 90 days, counted here from the entry into
force. -/
def statuteDeadlineMet (C : Cal) (needsAction : Bool) (entry approved : Nat) : Bool :=
  !needsAction || (decide (entry ≤ approved) && decide (approved ≤ fimPrazo C entry 90))

/-- Does the art. 2 change require statute action under n.º 6 (new CIM or altered area)? -/
def statuteActionNeeded : CimChange → Bool
  | .unchanged => false
  | .allAbsorbed => false
  | _ => true

/-- Source: Lei 75/2013 [anexo] art. 65 n.º 2 (vigor 1900-01-01). An autarquia that abandons an association within
the three years following its admission loses the benefits received and is barred for two years. The
three years are the window in which leaving has this penalty, not a period for an act: they end on
the anniversary, which is not moved. -/
def art65Penalty (joined left : Date) : Bool := decide (left ≤ addMonths joined 36)

/-- Source: Lei 75/2013 [decreto] art. 2 n.º 8 and [anexo] art. 137 (vigor 1900-01-01); DL 4/2015
[anexo] art. 87 f). The abandonment is exercised within 6 months after the entry into force. -/
def inExitWindow (C : Cal) (entry exercised : Date) : Bool :=
  decide (entry ≤ exercised) &&
    decide (exercised.toDays ≤ roll C.opn (addMonths entry 6).toDays)

/-- Source: Lei 75/2013 [decreto] art. 2 n.º 8 (vigor 1900-01-01). The abandonment right of n.º 2
– 5 exercised in that window is exempt from art. 65 n.º 2. -/
def abandonmentPenalty (C : Cal) (successionCase : Bool) (entry joined exercised : Date) : Bool :=
  if successionCase && inExitWindow C entry exercised then false else art65Penalty joined exercised

theorem penalty_waived_in_window (C : Cal) (entry joined exercised : Date)
    (h : inExitWindow C entry exercised = true) :
    abandonmentPenalty C true entry joined exercised = false := by
  simp [abandonmentPenalty, h]

/-- With the entry into force on 30 September 2013, the day after the local elections, the six
months end on Sunday, 30 March 2014, and the right can still be exercised on Monday. -/
example : inExitWindow pt ⟨2013, 9, 30⟩ ⟨2014, 3, 31⟩ = true ∧
    inExitWindow pt ⟨2013, 9, 30⟩ ⟨2014, 4, 1⟩ = false ∧
    inExitWindow pt ⟨2013, 9, 30⟩ ⟨2013, 9, 29⟩ = false := by
  decide +kernel

/-! ## Decreto art. 3 n.º 2 -/

/-- Source: Lei 75/2013 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Arts. 23–30 of Lei 45/2008 and 23–28 of
Lei 46/2008 remain in force until 31 December 2013. -/
def transitionalInForce (d : Date) : Bool := decide (d ≤ ⟨2013, 12, 31⟩)

/-! ## Art. 16 n.º 1 c) – d): the junta's limit on immovables -/

/-- Source: Lei 75/2013 [anexo] art. 16 n.º 1 c) (vigor 1900-01-01). Multiple of the RMMG up to which the junta may
acquire, alienate or encumber immovables: 220 (≤ 5000 electors), 300 (> 5000 and < 20 000), 400 (> 20 000).
`none` where the text gives no bracket. -/
def juntaLimitFactor (voters : Nat) : Option Nat :=
  if voters ≤ 5000 then some 220
  else if voters < 20000 then some 300
  else if voters > 20000 then some 400
  else none

/-- Junta limit in cents. -/
def juntaLimit (rmmg : Nat) (voters : Nat) : Option Nat := (juntaLimitFactor voters).map (· * rmmg)

/-- Finding: exactly 20 000 electors is the only electorate that art. 16 n.º 1 c) does not name. Lei
169/1999 art. 5 n.º 1, which puts it in the lower bracket, serves as the criterion for the limit. -/
theorem juntaLimitFactor_eq_none_iff (v : Nat) : juntaLimitFactor v = none ↔ v = 20000 := by
  unfold juntaLimitFactor
  by_cases h1 : v ≤ 5000
  · simp [h1] <;> omega
  by_cases h2 : v < 20000
  · simp [h1, h2] <;> omega
  by_cases h3 : v > 20000
  · simp [h1, h2, h3] <;> omega
  · simp [h1, h2, h3] <;> omega

/-- Source: Lei 75/2013 [anexo] art. 16 n.º 1 d) (vigor 1900-01-01). The junta may sell in hasta pública above the
c) limit without assembly authorisation if the sale results from executing the opções do plano and the deliberation
was approved by two thirds of the assembly members in office. -/
def art16dSaleAllowed (hastaPublica fromPlan : Bool) (membersInOffice votesFor : Nat) : Bool :=
  hastaPublica && fromPlan && decide (3 * votesFor ≥ 2 * membersInOffice)

theorem art16d_twoThirds_reuse (E f : Nat) :
    art16dSaleAllowed true true E f = true ↔ Law.Majorias.Votes.twoThirdsEff E f := by
  simp [art16dSaleAllowed, Law.Majorias.Votes.twoThirdsEff]

/-! ## Art. 9: assembleia de freguesia -/

/-- What is done with a good of the autarquia. -/
inductive Operacao where
  | aquisicao | alienacao | oneracao
  deriving DecidableEq, Repr

/-- Source: Lei 75/2013 [anexo] arts. 9 n.º 1 e), 16 n.º 1 d) (vigor 1900-01-01). Assembly
authorisation is required for an immovable worth more than the junta limit of art. 16 c), except for
a sale that art. 16 d) allows (`hastaPublica16d`, see `art16dSaleAllowed`); `none` where alínea c)
names no bracket (20 000 electors). -/
def freguesiaAuthNeeded (rmmg voters value : Nat) (operacao : Operacao)
    (hastaPublica16d : Bool) : Option Bool :=
  (juntaLimit rmmg voters).map fun lim =>
    decide (value > lim) && !(operacao == .alienacao && hastaPublica16d)

/-- Above the limit (220 × 870 €), a sale in hasta pública that follows from a plan approved by 6 of
9 members needs no authorisation; with 5 votes it does, and so does a purchase. -/
example :
    freguesiaAuthNeeded 87000 4000 20000000 .alienacao (art16dSaleAllowed true true 9 6) =
        some false ∧
      freguesiaAuthNeeded 87000 4000 20000000 .alienacao (art16dSaleAllowed true true 9 5) =
        some true ∧
      freguesiaAuthNeeded 87000 4000 20000000 .aquisicao true = some true := by decide

/-- Consequence of `juntaLimitFactor_eq_none_iff` in the encoding only: the law does have a limit
for such a freguesia, by the criterion of Lei 169/1999 art. 5 n.º 1. -/
theorem freguesiaAuthNeeded_eq_none_at_20000 (rmmg value : Nat) (operacao : Operacao)
    (hastaPublica16d : Bool) :
    freguesiaAuthNeeded rmmg 20000 value operacao hastaPublica16d = none := by
  simp [freguesiaAuthNeeded, juntaLimit, juntaLimitFactor]

/-- Source: Lei 75/2013 [anexo] art. 9 n.º 2 e) (vigor 1900-01-01). The president's written information must reach
the president of the mesa at least five days before the session starts. -/
def freguesiaInfoTimely (sentDay sessionStart : Nat) : Bool := decide (sentDay + 5 ≤ sessionStart)

/-- Proposals of the junta to the assembly (art. 9 n.º 1). -/
inductive FregProposal where
  | planBudget | accounts | externalRegs | staffMap | other
  deriving DecidableEq, Repr

/-- Source: Lei 75/2013 [anexo] art. 9 n.º 3 (vigor 1900-01-01). The assembly cannot amend the proposals of n.º 1
a), f), m) nor the documents of b); it can only accept or reject (recommendations may go into a new proposal). -/
def fregAmendable : FregProposal → Bool
  | .other => true
  | _ => false

/-! ## Art. 11 and 27: ordinary sessions -/

/-- Source: Lei 75/2013 [anexo] art. 11 n.º 1 (vigor 1900-01-01). The `i`-th (1-based) of the four ordinary
sessions of the assembleia de freguesia is held in April, June, September, November or December, convened at least
8 days ahead by edital and registered letter or protocol. -/
def fregOrdinaryOk (i month : Nat) (convDay sessionDay : Nat) (editalAndLetter : Bool) : Bool :=
  let monthOk := match i with
    | 1 => month == 4 | 2 => month == 6 | 3 => month == 9
    | 4 => month == 11 || month == 12 | _ => false
  monthOk && editalAndLetter && decide (convDay + 8 ≤ sessionDay)

/-- Source: Lei 75/2013 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Accounts of the previous year in
the first session. -/
def fregAccountsSession (i : Nat) : Bool := i == 1

/-- Source: Lei 75/2013 [anexo] art. 61 (vigor 1900-01-01). After by-elections in November or
December, last day to approve the plan and the budget of the year `ano`: the end of April, passed to
the next working day if the service is closed on the 30th. -/
def fimArt61 (C : Cal) (ano : Nat) : Nat := fimPrazo C (Date.toDays ⟨ano, 4, 30⟩) 0

/-- Source: Lei 75/2013 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Plan and budget for next year in
the fourth session, save art. 61: then in any session, on `dia`, up to `fimArt61`. -/
def fregBudgetSession (C : Cal) (anoArt61 : Option Nat) (i dia : Nat) : Bool :=
  match anoArt61 with
  | some ano => decide (dia ≤ fimArt61 C ano)
  | none => i == 4

/-- Source: Lei 75/2013 [anexo] art. 27 n.º 1 (vigor 2020-11-05). The five ordinary sessions of the assembleia
municipal: February, April, June, September, November or December, with 8 days' notice by edital and letter. -/
def munOrdinaryOk (i month : Nat) (convDay sessionDay : Nat) (editalAndLetter : Bool) : Bool :=
  let monthOk := match i with
    | 1 => month == 2 | 2 => month == 4 | 3 => month == 6 | 4 => month == 9
    | 5 => month == 11 || month == 12 | _ => false
  monthOk && editalAndLetter && decide (convDay + 8 ≤ sessionDay)

/-- Source: Lei 75/2013 [anexo] art. 27 n.º 2 (vigor 2020-11-05). Accounts in the April session. -/
def munAccountsMonth (month : Nat) : Bool := month == 4

/-- Source: Lei 75/2013 [anexo] art. 27 n.º 2 (vigor 2020-11-05). Plan and budget in the
November/December session, save art. 61: then in any session up to `fimArt61`. -/
def munBudgetSession (C : Cal) (anoArt61 : Option Nat) (sessao : Date) : Bool :=
  match anoArt61 with
  | some ano => decide (sessao.toDays ≤ fimArt61 C ano)
  | none => sessao.m == 11 || sessao.m == 12

/-- After by-elections in December 2025, art. 61 lets the budget of 2026 be approved until 30 April
2026, and not in June. The accounts keep their session. -/
example : munBudgetSession pt (some 2026) ⟨2026, 4, 30⟩ = true ∧
    munBudgetSession pt (some 2026) ⟨2026, 6, 15⟩ = false ∧
    munAccountsMonth 9 = false := by decide +kernel

/-- Both bodies examine the accounts in April: the freguesia's first session and the municipal April session. -/
theorem accounts_both_in_april (c d : Nat) :
    fregOrdinaryOk 1 4 c d true = decide (c + 8 ≤ d) ∧ munOrdinaryOk 2 4 c d true = decide (c + 8 ≤ d) := by
  simp [fregOrdinaryOk, munOrdinaryOk]

/-! ## Art. 12: extraordinary sessions of the assembleia de freguesia -/

/-- Source: Lei 169/1999 [corpo] art. 5 (vigor 1900-01-01). Members of the assembleia de freguesia: 7 (≤ 1000
electors), 9 (≤ 5000), 13 (≤ 20 000), 19 (> 20 000); above 30 000, one more per 10 000 beyond, made odd. -/
def assemblyMembers (voters : Nat) : Nat :=
  if voters ≤ 1000 then 7
  else if voters ≤ 5000 then 9
  else if voters ≤ 20000 then 13
  else if voters ≤ 30000 then 19
  else
    let n := 19 + (voters - 30000) / 10000
    if n % 2 = 0 then n + 1 else n

/-- Source: Lei 169/1999 [corpo] art. 21 n.º 1 (vigor 1900-01-01). With 150 electors or fewer the assembly is
replaced by the plenário of citizens. -/
def hasAssembly (voters : Nat) : Bool := decide (voters > 150)

/-- Source: Lei 75/2013 [anexo] art. 12 n.º 1 c) (vigor 1900-01-01). Citizens needed: 30 × members when the
freguesia has ≤ 5000 electors, 50 × members otherwise. -/
def fregCitizenThreshold (members voters : Nat) : Nat :=
  if voters ≤ 5000 then 30 * members else 50 * members

/-- Who requests an extraordinary session. -/
inductive FregRequester where
  | mesa
  | juntaPresident (perJuntaDeliberation : Bool)
  | members (count : Nat)
  | citizens (count : Nat)

/-- Source: Lei 75/2013 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Valid initiative: the mesa; the junta president
following a junta deliberation; one third of the members; enough registered citizens. -/
def fregExtraValid (members voters : Nat) : FregRequester → Bool
  | .mesa => true
  | .juntaPresident d => d
  | .members k => decide (3 * k ≥ members)
  | .citizens k => decide (k ≥ fregCitizenThreshold members voters) && decide (k ≤ voters)

/-- Finding: for 151 – 209 electors the citizens' route is impossible: the threshold exceeds the electorate. -/
theorem citizen_request_unreachable (v k : Nat) (h1 : 150 < v) (h2 : v < 210) :
    hasAssembly v = true ∧ fregExtraValid (assemblyMembers v) v (.citizens k) = false := by
  have hm : assemblyMembers v = 7 := by simp [assemblyMembers]; omega
  refine ⟨by simp [hasAssembly]; omega, ?_⟩
  rw [hm]
  simp [fregExtraValid, fregCitizenThreshold]
  have : v ≤ 5000 := by omega
  simp [this]; omega

/-- From 210 electors on the route is open (the threshold never exceeds the electorate again). -/
theorem citizen_request_reachable_from_210 :
    ∀ v, v < 40000 → 210 ≤ v → fregCitizenThreshold (assemblyMembers v) v ≤ v := by
  intro v h1 h2
  simp only [fregCitizenThreshold, assemblyMembers]
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

theorem freguesia_citizen_cliff :
    fregCitizenThreshold (assemblyMembers 5000) 5000 = 270 ∧
    fregCitizenThreshold (assemblyMembers 5001) 5001 = 650 := by decide

/-- Source: Lei 75/2013 [anexo] art. 12 n.º 2, art. 137 (vigor 1900-01-01). The president convenes
within five days of the initiative or request (`requestDay`); n.º 3: the session is held 3 to 10
days after the convocation. -/
def extraScheduleOk (C : Cal) (requestDay convDay sessionDay : Nat) : Bool :=
  decide (requestDay ≤ convDay) && decide (convDay ≤ fimPrazo C requestDay 5) &&
    decide (convDay + 3 ≤ sessionDay) && decide (sessionDay ≤ convDay + 10)

/-- Source: Lei 75/2013 [anexo] art. 12 n.º 4 (vigor 1900-01-01). If the president does not convene, the requesters
may convene directly (same deadlines, publicised locally). -/
def requestersMayConvene (presidentConvenedInTime : Bool) : Bool := !presidentConvenedInTime

theorem extra_session_window (C : Cal) (r c s : Nat) (h : extraScheduleOk C r c s = true) :
    r + 3 ≤ s ∧ s ≤ fimPrazo C r 5 + 10 := by
  simp [extraScheduleOk] at h
  omega

/-- A request received on Monday 2 March 2026: the five days end on Saturday, the session may still
be convened on Monday the 9th, and held on the 19th, 17 days after the request. -/
theorem extra_session_after_17_days :
    extraScheduleOk pt (D 2026 3 2) (D 2026 3 9) (D 2026 3 19) = true := by
  decide +kernel

/-! ## Art. 13 and 29: the mesa -/

/-- Source: Lei 75/2013 [anexo] art. 13 n.º 2, art. 29 n.º 2 and art. 137 (vigor 1900-01-01).
Absence justification: in writing to the mesa, until five days after the session or meeting. -/
def justificationTimely (C : Cal) (written : Bool) (sessionDay requestDay : Nat) : Bool :=
  written && decide (requestDay ≤ fimPrazo C sessionDay 5)

/-- Session on Monday, 2 March 2026: a request of the Friday before is in time; the last day is
Monday, the 9th. -/
example : justificationTimely pt true (D 2026 3 2) (D 2026 2 27) = true ∧
    justificationTimely pt true (D 2026 3 2) (D 2026 3 9) = true ∧
    justificationTimely pt true (D 2026 3 2) (D 2026 3 10) = false := by decide +kernel

/-- Source: Lei 75/2013 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Appeal from the mesa's deliberations lies to the
plenary; same in art. 29 n.º 3 (vigor 1900-01-01). -/
def mesaAppealForum : String := "plenário"

/-! ## Art. 18: presidente da junta -/

/-- Source: Lei 75/2013 [anexo] art. 18 n.º 1 d), r), x) (vigor 2017-01-01). Maximum days: 30 to answer assembly
members' requests (via the mesa), 10 to forward definitive audit reports, 20 to answer registered citizens. -/
inductive PresDeadline where
  | answerMembers | forwardAudit | answerCitizens
  deriving DecidableEq, Repr

def presDeadlineDays : PresDeadline → Nat
  | .answerMembers => 30
  | .forwardAudit => 10
  | .answerCitizens => 20

/-- Source: Lei 75/2013 [anexo] art. 18 n.º 1 d), r), x) (vigor 2017-01-01) and art. 137. The act is
not earlier than the request it answers or the report it forwards. -/
def presTimely (C : Cal) (k : PresDeadline) (receivedDay actDay : Nat) : Bool :=
  decide (receivedDay ≤ actDay) && decide (actDay ≤ fimPrazo C receivedDay (presDeadlineDays k))

/-- An audit report received on Wednesday 4 March 2026 may be forwarded until Monday 16, because the
tenth day is a Saturday. -/
example :
    presTimely pt .forwardAudit (Date.toDays ⟨2026, 3, 4⟩) (Date.toDays ⟨2026, 3, 16⟩) = true ∧
    presTimely pt .forwardAudit (Date.toDays ⟨2026, 3, 4⟩) (Date.toDays ⟨2026, 3, 17⟩) = false := by
  decide +kernel

/-- Source: Lei 75/2013 [anexo] art. 18 n.º 4 (vigor 2017-01-01). The president may delegate to the vogais the
alíneas d), g), h), i), j), l), m), n), p), u), w), x), y) of n.º 1 (letters as characters). -/
def presDelegable (alinea : Char) : Bool := alinea ∈ ['d','g','h','i','j','l','m','n','p','u','w','x','y']

/-- Forwarding audit reports (r) is not delegable, while both answer duties (d, x) are. -/
theorem delegable_deadlines :
    presDelegable 'd' = true ∧ presDelegable 'x' = true ∧ presDelegable 'r' = false := by decide

/-! ## Art. 21 and 22: junta meetings -/

/-- Source: Lei 75/2013 [anexo] art. 21 n.º 2 (vigor 1900-01-01). A change of the fixed day and hour of ordinary
meetings is communicated to every member at least three days ahead by registered letter or protocol. -/
def changeNoticeOk (registeredOrProtocol : Bool) (noticeDay meetingDay : Nat) : Bool :=
  registeredOrProtocol && decide (noticeDay + 3 ≤ meetingDay)

/-- Source: Lei 75/2013 [anexo] art. 22 n.º 1 (vigor 1900-01-01). A request by the majority of the junta members
cannot be refused. -/
def mustConvene (members requesters : Nat) : Bool := decide (2 * requesters > members)

/-- Source: Lei 75/2013 [anexo] art. 22 n.º 2 – 3 (vigor 1900-01-01). Days counted from receipt of the request:
the meeting is on one of the eight following days, convened at least five days ahead by edital and letter. -/
def juntaExtraOk (editalAndLetter : Bool) (convDay meetingDay : Nat) : Bool :=
  editalAndLetter && decide (1 ≤ meetingDay) && decide (meetingDay ≤ 8) && decide (convDay + 5 ≤ meetingDay)

/-- Source: Lei 75/2013 [anexo] art. 22 n.ºs 1, 2 (vigor 1900-01-01). A meeting on the president's
own initiative has the five days of notice, by edital and letter, and no window of eight days. -/
def juntaOwnInitiativeOk (editalAndLetter : Bool) (convDay meetingDay : Nat) : Bool :=
  editalAndLetter && decide (convDay + 5 ≤ meetingDay)

/-- Source: Lei 75/2013 [anexo] art. 22 n.º 4 (vigor 1900-01-01). Requesters may convene directly if the president
does not. -/
def juntaRequestersMayConvene (presidentConvened : Bool) : Bool := !presidentConvened

theorem junta_extra_convocation_by_day3 (c m : Nat) (h : juntaExtraOk true c m = true) : c ≤ 3 := by
  simp [juntaExtraOk] at h; omega

/-! ## Art. 25: assembleia municipal -/

/-- Source: Lei 75/2013 [anexo] art. 25 n.º 1 i) (vigor 1900-01-01), art. 33 n.º 1 h) (vigor
2024-01-01). Assembly authorisation is required for immovables above 1000 × RMMG, except for a sale
that art. 33 n.º 1 h) allows (`hastaPublica33h`, an input), and to sell or encumber artistic goods
or values, whatever their value. -/
def munAuthNeeded (rmmg value : Nat) (imovel artistico : Bool) (operacao : Operacao)
    (hastaPublica33h : Bool) : Bool :=
  (imovel && decide (value > 1000 * rmmg) && !(operacao == .alienacao && hastaPublica33h)) ||
    (artistico && operacao != .aquisicao)

/-- Buying a painting of 5 000 € needs no authorisation, and selling it does. An immovable of
1 000 000 € needs it, unless it is sold as art. 33 n.º 1 h) allows. -/
example : munAuthNeeded 87000 500000 false true .aquisicao false = false ∧
    munAuthNeeded 87000 500000 false true .alienacao false = true ∧
    munAuthNeeded 87000 100000000 true false .alienacao false = true ∧
    munAuthNeeded 87000 100000000 true false .alienacao true = false := by decide

/-- Source: Lei 75/2013 [anexo] art. 25 n.º 2 c) (vigor 1900-01-01). The mayor's written information reaches the
assembly president at least five days before the session. -/
def munInfoTimely (sentDay sessionStart : Nat) : Bool := decide (sentDay + 5 ≤ sessionStart)

inductive MunProposal where
  | planBudget | immovables | servicesOrg | accounts | other
  deriving DecidableEq, Repr

/-- Source: Lei 75/2013 [anexo] art. 25 n.º 3 (vigor 1900-01-01). Unamendable: n.º 1 a), i), m) and n.º 2 l). -/
def munAmendable : MunProposal → Bool
  | .other => true
  | _ => false

/-- Source: Lei 75/2013 [anexo] art. 25 n.º 4 (vigor 1900-01-01). A loan authorisation proposal must carry offers of
at least three credit institutions and the borrowing-capacity map. -/
def loanProposalAdmissible (offers : Nat) (capacityMap : Bool) : Bool := decide (offers ≥ 3) && capacityMap

/-- Source: Lei 75/2013 [anexo] art. 25 n.º 5 (vigor 1900-01-01). At most two convocations a year of the
metropolitan/intermunicipal executive (a) and at most one censure motion per mandate (b). -/
def mayConvokeExecutive (alreadyThisYear : Nat) : Bool := decide (alreadyThisYear < 2)
def mayCensure (alreadyThisMandate : Nat) : Bool := decide (alreadyThisMandate < 1)

/-! ## Art. 28: extraordinary municipal sessions -/

/-- Source: Lei 75/2013 [anexo] art. 28 n.º 1 c) (vigor 1900-01-01). Citizens needed: 5 % of the electors, capped at
2500 (`k` suffices iff `20 k ≥ electors` or `k ≥ 2500`). -/
def munCitizensSuffice (voters k : Nat) : Bool := decide (20 * k ≥ voters) || decide (k ≥ 2500)

inductive MunRequester where
  | president | mesa
  | mayor (perCamaraDeliberation : Bool)
  | members (count : Nat)
  | citizens (count : Nat)

/-- Source: Lei 75/2013 [anexo] art. 28 n.º 1 (vigor 1900-01-01). Valid initiative: the president, the mesa, the
mayor following a câmara deliberation, one third of the members, or enough citizens. n.º 2 – 4: same 5-day,
3–10-day and self-convening rules as `extraScheduleOk` / `requestersMayConvene`. -/
def munExtraValid (members voters : Nat) : MunRequester → Bool
  | .president => true
  | .mesa => true
  | .mayor d => d
  | .members k => decide (3 * k ≥ members)
  | .citizens k => munCitizensSuffice voters k

/-- Source: Lei 75/2013 [anexo] art. 28 n.º 2 – 3, art. 137 (vigor 1900-01-01). Convene within 5
days; hold 3 – 10 days after. -/
def munExtraScheduleOk (C : Cal) (requestDay convDay sessionDay : Nat) : Bool :=
  extraScheduleOk C requestDay convDay sessionDay

/-- The 2500 cap binds (fewer than 5 % suffice) exactly above 50 000 electors. -/
theorem municipal_cap_binding_iff (v : Nat) :
    (munCitizensSuffice v 2500 = true ∧ 20 * 2500 < v) ↔ 50000 < v := by
  simp [munCitizensSuffice] <;> omega

end Law.Acts.Lei_75_2013.P019
