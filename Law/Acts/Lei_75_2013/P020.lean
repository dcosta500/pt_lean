import Law.Common
import Law.Majorias.Votes
import Law.Eleicoes.Hondt
import Law.Prazos.Counting

/-!
# Lei 75/2013 (regime jurídico das autarquias locais, anexo I), batch 020

## Articles formalized
* 33 (câmara competences: real estate up to 1000 × RMMG, hasta-pública alienation above it with the 2/3 AM vote,
  the 30-day limit for "recursos hierárquicos impróprios"), 34 (delegation in the president: the excepted
  alíneas, the appeal and its 30-day limit), 35 (presidential competences: embargo grounds, the 10-day limit
  for audit reports, urgent acts subject to ratification), 38 (delegation in dirigentes: the delegable alíneas,
  unpaid leave up to one year, the specific act for representation).
* 40, 41 (ordinary meetings weekly or fortnightly, 3-day notice of changes; extraordinary meetings on 1/3
  requisition, 2-day notice, date within 8 days, fallback convocation), 42, 43 (support offices: composition by
  electors, the swaps of n.ºs 4 – 5, pay 90/80/60 %), 48 (first meeting within 5 days, 2-day notice),
  49 (monthly public meeting, 2 business days of publicity, coima 150 – 750 €), 50 (items outside the agenda),
  53 (5/8 business days for items, agenda 2 business days before), 54 (quorum, plurality, casting vote),
  56 (edital during 5 of 10 days, 30-day publication, eligible newspapers), 57 (efficacy after ata or minuta),
  60 (certidões in 8 days, free), 65 (leaving an association, 3-year clawback and 2-year ban).
* 70, 89 (metropolitan / intermunicipal council meetings), 74 (election of the metropolitan executive: 20 – 45
  days, 5-day communication, the double majority with weighted votes), 77 (pay of the metropolitan executive),
  80 (CIM: ≥ 5 municipalities and ≥ 85 000 inhabitants), 83 (seats in the intermunicipal assembly, Hondt),
  94 (election of the intermunicipal executive).

## Modelling choices and readings
* General rule, [anexo] art. 137: «Salvo disposição em contrário, os prazos previstos na presente
  lei são contínuos.» So Saturdays, Sundays and holidays count, which departs from DL 4/2015 [anexo]
  (CPA) art. 87 c). The rest of the CPA applies to local authorities (art. 2 n.ºs 1 and 4 b)): the
  day of the event is not counted (87 b)), and an end on a day on which the service is closed moves
  to the next working day (87 f)).
* Days are `Nat` day numbers (`Law.Date.toDays`). `fimPrazo` moves the end of what a service or
  organ decides, sends or issues: 33 n.º 1 xx), 34 n.º 3, 35 n.º 2 o), 38 n.º 5, 60 n.º 2 and the
  communication of 74 n.º 3.
* The ends of the other periods are not moved. The law fixes the days on which a meeting or a vote
  may take place (41, 48, 70, 74 n.º 2, 89, 94), and the posting and publication of 56 (edital,
  site, bulletin, newspapers) are not acts before a service. Those days may be a Sunday or a
  holiday.
* "Com a antecedência de n dias" (40, 41, 48) is `conv + n ≤ meeting`, in running days. 49 and 53
  say «dias úteis», the exception that art. 137 allows: they use a calendar predicate `biz`, and the
  days of notice are those in `[notice, meeting)` (the meeting day is not counted, the notice day is).
* Alíneas of art. 33 n.º 1 and art. 35 are numbered `a = 1, …, z = 26, aa = 27, …, zz = 52, aaa = 53, …, ddd = 56`.
* Art. 42 n.º 1 a) "um adjunto ou secretário" is base (1 adjunto, 0 secretários) with the n.º 5 swap; n.º 4 (one
  extra adjunto or secretário if no chefe) and n.º 5 (secretários for adjuntos) are linear constraints.
* Art. 42 n.º 2 d): the cap on the vereadores counted ("número de vereadores indispensável para assegurar uma
  maioria de membros da câmara ... a tempo inteiro") depends on whether the (full-time) president is counted; both
  readings are given and differ by exactly one (`vereacao_cap_readings_differ`).
* Art. 54: the casting vote follows the president's own vote; if the president abstained, a tie is not approved.
* Art. 74 n.º 7: "maioria dos votos favoráveis" in an assembly is read as favourable > half of votes cast there;
  the weighted test is favourable weighted votes > half of the total electors (computed exactly on a common
  denominator, the product of the assemblies' sizes).
* Art. 65: "nos três anos seguintes" and "durante um período de dois anos" end on the corresponding
  day (`addMonths`), and that day still counts (Código Civil, art. 279 c)). They are not periods for
  an act, and their end is not moved from a Sunday or holiday to the next working day.
* Judgment facts ("motivo de urgência", "circunstâncias excecionais", "devidamente justificadas")
  are `Bool` inputs. Values outside the text (RMMG, vereador pay, PR pay) are parameters.

## Findings
* `ddd_delegable_but_o_p_not`: depends on the reading. The list of exceptions of art. 34 n.º 1 to
  the delegation in the president has the support decisions of art. 33 n.º 1 o) and p), but not
  alínea ddd) (support, «em complementaridade com o Estado», to higher-education institutions, the
  science system and the SNS), added by Lei 82/2023 art. 303.
  - ddd) is of the same nature as o) and p) and was forgotten when it was added: to the letter it is
    delegable, while they are not.
  - It was left out on purpose, because its support is given «nas condições a definir em
    contrato-programa»; or that support also falls under o), which is not delegable. No defect. No
    theorem encodes this reading.

## Other theorems and notes
* `real_estate_cases_disjoint`: g) and h) of art. 33 n.º 1 never apply to the same value.
* `latest_presidential_convocation`, `first_meeting_latest_convocation`: the 8-day window with 2 days of notice
  forces the convocation by day 6 after receipt; the 5-day first meeting by day 3 after constitution.
* `business_notice_implies_calendar`, `weekend_calendar_ok_business_not`: art. 53 n.º 2 (2 business days) is
  always at least as strict as the 2 calendar days of arts. 41 n.º 2 / 48, and strictly stricter over a weekend
  (note, not a finding: the minimum is a floor, the organ can give more notice).
* `extraordinary_item_request_before_requisition`: in a meeting requested under art. 41 n.ºs 1 and 3, an item
  under art. 53 n.º 1 b) (8 business days) must be asked on or before the day the requisition was received.
* `pres_swaps_never_increase_cost`: the n.º 4 – 5 swaps of art. 42 never raise the art. 43 pay bill.
* `single_vote_suffices`, `quorum_iff_crp`: art. 54 reuses the CRP quorum; one vote can carry a deliberation.
* `elected_majority_in_half`, `majorities_but_weighted_fails`, `weighted_but_too_few_assemblies`: both locks of
  art. 74 n.º 7 bite.
* `association_ban_within_five_years`: the ban of art. 65 n.º 2 never goes beyond the fifth
  anniversary of joining, and may last until the end of that day.
* Art. 94 n.º 2 says "a comunicação a que se refere o dia anterior" (for "número anterior"): drafting slip,
  harmless. Art. 35 n.º 1 j) excludes the norma de controlo interno from the AM, which art. 33 n.º 1 i) leaves
  ambiguous; no conflict in the outcome.

## Left out
Purely descriptive competences of art. 33 n.º 1 (other than g, h, xx), 35 n.º 1 – 2 (other than k, o), the list
of art. 38 n.º 2 – 3 except c), art. 33 n.º 2 (refers to special legislation), art. 43 n.º 5 and 77 n.º 12
(refer to other regimes), art. 56 n.º 3 (cost tables by portaria), art. 57 n.º 1 (contents of the ata),
art. 80 n.ºs 1 – 3 (constitution by contract, statutory contents).
-/

namespace Law.Acts.Lei_75_2013.P020

open Law
open Law.Prazos (Cal addMonths roll)

/-! ## Calendar helpers -/

/-- Source: Lei 75/2013 [anexo] art. 137 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b) and f).
Last day of a period of `dias` running days from day `inicio`, for an act of a service or organ. -/
def fimPrazo (C : Cal) (inicio dias : Nat) : Nat := roll C.opn (inicio + dias)

/-- Number of days `d` in `[a, m)` with `biz d`: business days of notice before a meeting on day `m`. -/
def bizCount (biz : Nat → Bool) (a m : Nat) : Nat :=
  ((List.range (m - a)).filter (fun i => biz (a + i))).length

theorem bizCount_le (biz : Nat → Bool) (a m : Nat) : bizCount biz a m ≤ m - a := by
  unfold bizCount
  exact Nat.le_trans (List.length_filter_le _ _) (by simp)

/-! ## Art. 33: câmara competences -/

/-- Source: Lei 75/2013 [anexo] art. 33 n.º 1 g) (vigor 2024-01-01). The câmara may acquire, alienate or
encumber real estate of value up to 1000 times the RMMG (`rmmg` a parameter). -/
def camaraRealEstate (value rmmg : Cents) : Bool := decide (value ≤ 1000 * rmmg)

/-- Source: Lei 75/2013 [anexo] art. 33 n.º 1 h) (vigor 2024-01-01). Alienation in hasta pública, without AM
authorization, of real estate above 1000 × RMMG: it must result from executing the opções do plano and that
deliberation must have had 2/3 of the AM members em efetividade de funções (`fav` of `eff`). -/
def camaraHastaPublica (value rmmg : Cents) (hastaPublica fromPlanExecution : Bool) (fav eff : Nat) : Bool :=
  decide (value > 1000 * rmmg) && hastaPublica && fromPlanExecution && decide (3 * fav ≥ 2 * eff)

/-- Source: Lei 75/2013 [anexo] art. 33 n.º 1 xx) (vigor 2024-01-01) and art. 137. The câmara
decides a "recurso hierárquico impróprio" against the board of the serviços municipalizados within
30 days of its filing, and not before it. -/
def recursoImproprioInTime (C : Cal) (filed decided : Nat) : Bool :=
  decide (filed ≤ decided) && decide (decided ≤ fimPrazo C filed 30)

theorem real_estate_cases_disjoint (v r : Cents) (h b : Bool) (f e : Nat) :
    ¬ (camaraRealEstate v r = true ∧ camaraHastaPublica v r h b f e = true) := by
  rintro ⟨h1, h2⟩
  simp [camaraRealEstate, camaraHastaPublica] at h1 h2
  unfold Cents at *
  omega

/-! ## Art. 34: delegation in the president -/

/-- Source: Lei 75/2013 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Alíneas of art. 33 n.º 1 excepted from
delegation: a), b), c), e), i), j), k), m), n), o), p), s), u), z), aa), hh), oo), vv), aaa), ccc). -/
def art34Excepted : List Nat := [1, 2, 3, 5, 9, 10, 11, 13, 14, 15, 16, 19, 21, 26, 27, 34, 41, 48, 53, 55]

/-- Source: Lei 75/2013 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Whether the câmara may delegate
alínea `k` of art. 33 n.º 1 (alíneas a – ddd, numbered 1 – 56) in its president, with possible
subdelegation in vereadores. The regimento (art. 39 a)), which is not one of these alíneas, cannot
be delegated either. -/
def delegableInPresident (k : Nat) : Bool := decide (1 ≤ k ∧ k ≤ 56) && !(art34Excepted.contains k)

/-- Source: Lei 75/2013 [anexo] art. 34 n.º 3 (vigor 1900-01-01). An appeal to the câmara against a delegated
decision may be grounded on illegality or inconvenience, and is decided within 30 days. -/
def delegatedAppealAdmissible (illegality inconvenience : Bool) : Bool := illegality || inconvenience

/-- Source: Lei 75/2013 [anexo] art. 34 n.º 3 and art. 137 (vigor 1900-01-01). The appeal is decided
"no prazo máximo de 30 dias", and not before its filing. -/
def delegatedAppealInTime (C : Cal) (filed decided : Nat) : Bool :=
  decide (filed ≤ decided) && decide (decided ≤ fimPrazo C filed 30)

/-- Finding that depends on the reading: alíneas o) (15) and p) (16), support to entities, are not
delegable; ddd) (56), support to higher education, science and the SNS, is. If ddd) was left out of
the exceptions on purpose, or its support also falls under o), there is no defect. -/
theorem ddd_delegable_but_o_p_not :
    delegableInPresident 56 = true ∧ delegableInPresident 15 = false ∧ delegableInPresident 16 = false := by
  decide

/-- The real-estate competences g) and h) are delegable; the plans and budget (a, c) are not. -/
theorem real_estate_delegable :
    delegableInPresident 7 = true ∧ delegableInPresident 8 = true ∧ delegableInPresident 1 = false ∧
      delegableInPresident 3 = false := by decide

/-! ## Art. 35: president of the câmara -/

/-- Source: Lei 75/2013 [anexo] art. 35 n.º 2 k) (vigor 1900-01-01). Grounds to embargo and order demolition of
works by private persons: (i) no licence or prior control, or non-compliance with its conditions; (ii) violation
of regulations, posturas, preventive measures, provisional norms, priority areas or effective municipal plans. -/
def embargoAllowed (noPriorControl breachesConditions violatesRules : Bool) : Bool :=
  noPriorControl || breachesConditions || violatesRules

/-- Source: Lei 75/2013 [anexo] art. 35 n.º 2 o) and art. 137 (vigor 1900-01-01). Copies of final
audit/tutelage reports go to the câmara and the AM within 10 days of receipt, and not before it. -/
def auditReportInTime (C : Cal) (received sent : Nat) : Bool :=
  decide (received ≤ sent) && decide (sent ≤ fimPrazo C received 10)

/-- Status of an act the president performs in place of the câmara. -/
inductive UrgentStatus | notPermitted | valid | annullable
  deriving DecidableEq, Repr

/-- Source: Lei 75/2013 [anexo] art. 35 n.º 3 (vigor 1900-01-01). In exceptional circumstances, when for urgency
the câmara cannot meet extraordinarily, the president may perform any câmara act; it must be ratified at the first
meeting held afterwards, "sob pena de anulabilidade". -/
def urgentAct (exceptional urgent cannotMeet ratifiedAtFirstMeeting : Bool) : UrgentStatus :=
  if exceptional && urgent && cannotMeet then
    (if ratifiedAtFirstMeeting then .valid else .annullable)
  else .notPermitted

/-! ## Art. 38: delegation in dirigentes -/

/-- Source: Lei 75/2013 [anexo] art. 38 n.º 1 (vigor 2024-03-01). Alíneas of art. 35 n.º 1 delegable in the
dirigente: a), b), c), g), h), k), v). -/
def art38FromN1 : List Nat := [1, 2, 3, 7, 8, 11, 22]

/-- Source: Lei 75/2013 [anexo] art. 38 n.º 1 (vigor 2024-03-01). Alíneas of art. 35 n.º 2 delegable in the
dirigente: d), f), h), i), m), p). -/
def art38FromN2 : List Nat := [4, 6, 8, 9, 13, 16]

/-- Source: Lei 75/2013 [anexo] art. 38 n.º 4 (vigor 2024-03-01). Delegation of art. 35 n.º 1 alínea `k` in a
dirigente; for alínea a) (representation) it requires an act specifically directed at each representation. -/
def delegableToDirigente (k : Nat) (specificActForRepresentation : Bool) : Bool :=
  art38FromN1.contains k && (k != 1 || specificActForRepresentation)

/-- Source: Lei 75/2013 [anexo] art. 38 n.º 2 c) (vigor 2024-03-01). The delegated power to grant unpaid leave
covers leaves up to one year (`months ≤ 12`). -/
def unpaidLeaveDelegable (months : Nat) : Bool := decide (months ≤ 12)

/-- Source: Lei 75/2013 [anexo] art. 38 n.º 5 (vigor 2024-03-01) and art. 137. Appeals against
dirigentes' delegated decisions follow art. 34 n.ºs 2 – 3: decided within 30 days. -/
def dirigenteAppealInTime (C : Cal) (filed decided : Nat) : Bool :=
  delegatedAppealInTime C filed decided

/-! ## Arts. 40 – 41: câmara meetings -/

/-- Source: Lei 75/2013 [anexo] art. 40 n.º 1 (vigor 1900-01-01). Ordinary meetings are weekly or, if the câmara
so decides, fortnightly (period in days). -/
def ordinaryPeriodOk (period : Nat) : Bool := period == 7 || period == 14

/-- Source: Lei 75/2013 [anexo] art. 40 n.º 4 (vigor 1900-01-01). A change of the fixed day and hour must be
justified and communicated to all members by protocol at least 3 days before. -/
def scheduleChangeOk (justified byProtocol : Bool) (communicated meeting : Nat) : Bool :=
  justified && byProtocol && decide (communicated + 3 ≤ meeting)

/-- Source: Lei 75/2013 [anexo] art. 41 n.º 1 (vigor 1900-01-01). An extraordinary meeting is convened by the
president or on requisition of at least one third of the members. -/
def extraordinaryInitiativeOk (byPresident : Bool) (requesters members : Nat) : Bool :=
  byPresident || decide (3 * requesters ≥ members)

/-- Source: Lei 75/2013 [anexo] art. 41 n.ºs 1, 2 (vigor 1900-01-01). A meeting on the president's
own initiative has the two days of notice, by protocol, and no window of eight days. -/
def ownInitiativeConvocationOk (byProtocol : Bool) (conv meeting : Nat) : Bool :=
  byProtocol && decide (conv + 2 ≤ meeting)

/-- Source: Lei 75/2013 [anexo] art. 41 n.ºs 2 – 4 (vigor 1900-01-01). On requisition received on
day `r`, the president convenes (on day `conv`, by protocol, ≥ 2 days ahead) a meeting on one of the
8 following days. The convocation is the one «que lhe tenha sido requerida» (n.º 4), so it does not
come before the requisition. -/
def presidentialConvocationOk (r conv meeting : Nat) : Bool :=
  decide (r ≤ conv ∧ r < meeting ∧ meeting ≤ r + 8 ∧ conv + 2 ≤ meeting)

/-- A convocation from the day before the requisition does not answer it; one from the same day
does. -/
example : presidentialConvocationOk 10 9 15 = false ∧
    presidentialConvocationOk 10 10 15 = true := by decide

/-- Source: Lei 75/2013 [anexo] art. 41 n.º 4 (vigor 1900-01-01). If the president does not convene as required,
the requesters may convene directly (the 8-day window and 2-day notice applying, from their convocation day). -/
def requestersMayConvene (presidentConvenedOk : Bool) : Bool := !presidentConvenedOk

theorem latest_presidential_convocation (r conv m : Nat) (h : presidentialConvocationOk r conv m = true) :
    conv ≤ r + 6 := by
  simp [presidentialConvocationOk] at h; omega

/-! ## Arts. 42 – 43: support offices -/

/-- Source: Lei 75/2013 [anexo] art. 42 n.º 1 (vigor 1900-01-01). Base (adjuntos, secretários) of the presidency
office besides the chefe: ≤ 50 000 electors one adjunto or secretário; ≤ 100 000 one of each; else two adjuntos
and one secretário. -/
def presBase (electors : Nat) : Nat × Nat :=
  if electors ≤ 50000 then (1, 0) else if electors ≤ 100000 then (1, 1) else (2, 1)

/-- Source: Lei 75/2013 [anexo] art. 42 n.ºs 1, 4, 5 (vigor 1900-01-01). A presidency office of `c` chefes, `a`
adjuntos, `s` secretários is allowed: at most one chefe; if no chefe, one extra adjunto or secretário (n.º 4);
extra secretários only in exchange for adjuntos (n.º 5). -/
def presAllowed (electors c a s : Nat) : Prop :=
  c ≤ 1 ∧ a ≤ (presBase electors).1 + (1 - c) ∧
    a + s ≤ (presBase electors).1 + (presBase electors).2 + (1 - c)

/-- Source: Lei 75/2013 [anexo] art. 42 n.º 2 d) (vigor 1900-01-01). Cap on the full-time vereadores counted in
large municipalities: the least number giving a full-time majority of the câmara of `n` members; `presCounted`
selects whether the president is counted among the full-time members. -/
def vereacaoCap (n : Nat) (presCounted : Bool) : Nat :=
  if presCounted then n / 2 else n / 2 + 1

theorem vereacaoCap_majority (n : Nat) (p : Bool) :
    2 * (vereacaoCap n p + (if p then 1 else 0)) > n := by
  cases p <;> simp [vereacaoCap] <;> omega

theorem vereacao_cap_readings_differ (n : Nat) : vereacaoCap n false = vereacaoCap n true + 1 := by
  simp [vereacaoCap]

/-- Source: Lei 75/2013 [anexo] art. 42 n.º 2 (vigor 1900-01-01). Base (adjuntos, secretários) of the vereação
office: ≤ 10 000 electors one secretário; ≤ 50 000 two; ≤ 100 000 three; else one adjunto and one secretário per
full-time vereador (`fullTime`), capped by `vereacaoCap`. -/
def verBase (electors fullTime n : Nat) (presCounted : Bool) : Nat × Nat :=
  if electors ≤ 10000 then (0, 1) else if electors ≤ 50000 then (0, 2)
  else if electors ≤ 100000 then (0, 3)
  else (min fullTime (vereacaoCap n presCounted), min fullTime (vereacaoCap n presCounted))

/-- Source: Lei 75/2013 [anexo] art. 42 n.ºs 2, 3, 5 (vigor 1900-01-01). An allowed vereação office (no chefe;
extra secretários only in exchange for adjuntos). -/
def verAllowed (electors fullTime n : Nat) (presCounted : Bool) (a s : Nat) : Prop :=
  a ≤ (verBase electors fullTime n presCounted).1 ∧
    a + s ≤ (verBase electors fullTime n presCounted).1 + (verBase electors fullTime n presCounted).2

/-- Source: Lei 75/2013 [anexo] art. 43 n.ºs 1 – 3 (vigor 1900-01-01). Pay rates over the base pay of a full-time,
exclusive vereador: chefe 90 %, adjunto 80 %, secretário 60 % (milli-percent). -/
def chefeRate : Rate := 90000
/-- Source: Lei 75/2013 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Adjunto: 80 % of the vereador base pay. -/
def adjuntoRate : Rate := 80000
/-- Source: Lei 75/2013 [anexo] art. 43 n.º 3 (vigor 1900-01-01). Secretário: 60 % of the vereador base pay. -/
def secretarioRate : Rate := 60000

/-- Source: Lei 75/2013 [anexo] art. 43 n.ºs 1 – 3 (vigor 1900-01-01). Total rate of an office with `c` chefes,
`a` adjuntos, `s` secretários; the bill is `scaled vereadorPay officeRate` (10⁻⁵ cent). -/
def officeRate (c a s : Nat) : Rate := chefeRate * c + adjuntoRate * a + secretarioRate * s

/-- Source: Lei 75/2013 [anexo] art. 43 n.º 4 (vigor 1900-01-01). Office members cease functions with the end of
the president's mandate. -/
def officeMemberInFunctions (designated presidentMandateActive : Bool) : Bool :=
  designated && presidentMandateActive

theorem pres_swaps_never_increase_cost (e c a s : Nat) (h : presAllowed e c a s) :
    officeRate c a s ≤ officeRate 1 (presBase e).1 (presBase e).2 := by
  obtain ⟨h1, h2, h3⟩ := h
  have hc : c = 0 ∨ c = 1 := by omega
  simp only [officeRate, chefeRate, adjuntoRate, secretarioRate]
  rcases hc with rfl | rfl <;> simp at h2 h3 <;> change (_ : Int) ≤ _ <;> omega

/-! ## Art. 48 – 50: first meeting, publicity, agenda -/

/-- Source: Lei 75/2013 [anexo] art. 48 (vigor 1900-01-01). The first meeting of an executive organ is held within
5 days of its constitution, convened by its president at least 2 days ahead (edital and registered letter or
protocol). -/
def firstMeetingOk (constituted conv meeting : Nat) (editalAndLetter : Bool) : Bool :=
  editalAndLetter && decide (constituted ≤ conv ∧ meeting ≤ constituted + 5 ∧ conv + 2 ≤ meeting)

theorem first_meeting_latest_convocation (c conv m : Nat) (e : Bool) (h : firstMeetingOk c conv m e = true) :
    conv ≤ c + 3 := by
  simp [firstMeetingOk] at h; omega

/-- Source: Lei 75/2013 [anexo] art. 49 n.ºs 2 – 3 (vigor 1900-01-01). Executive organs hold at least one public
meeting per month; every session or meeting is publicised at least 2 business days before. -/
def publicityOk (biz : Nat → Bool) (published meeting : Nat) : Bool := decide (bizCount biz published meeting ≥ 2)

/-- Source: Lei 75/2013 [anexo] art. 49 n.º 2 (vigor 1900-01-01). At least one public meeting in the month. -/
def monthlyPublicMeetingOk (publicMeetingsInMonth : Nat) : Bool := decide (publicMeetingsInMonth ≥ 1)

/-- Source: Lei 75/2013 [anexo] art. 49 n.º 5 (vigor 1900-01-01). Coima for a citizen who intervenes in the
discussions, applauds or disapproves: 150 € to 750 € (cents), applied by the juiz da comarca. -/
def coimaInterventionOk (amount : Cents) : Bool := decide (15000 ≤ amount ∧ amount ≤ 75000)

/-- Source: Lei 75/2013 [anexo] art. 50 (vigor 1900-01-01). Only agenda items may be deliberated; in an ordinary
session of a deliberative organ, items outside the agenda may be, if urgency is recognised by 2/3 of its members
(`urgencyVotes` of `members`). -/
def mayDeliberateItem (inAgenda deliberativeOrgan ordinarySession : Bool) (urgencyVotes members : Nat) : Bool :=
  inAgenda || (deliberativeOrgan && ordinarySession && decide (3 * urgencyVotes ≥ 2 * members))

/-! ## Art. 53: agenda -/

/-- Source: Lei 75/2013 [anexo] art. 53 n.º 1 (vigor 1900-01-01). An item indicated by a member must be put on the
agenda if within the organ's competence and requested in writing 5 business days (ordinary) or 8 business days
(extraordinary) before the session. -/
def itemMustBeIncluded (biz : Nat → Bool) (competent inWriting extraordinary : Bool) (req meeting : Nat) : Bool :=
  competent && inWriting && decide (bizCount biz req meeting ≥ (if extraordinary then 8 else 5))

/-- Source: Lei 75/2013 [anexo] art. 53 n.º 2 (vigor 1900-01-01). The agenda, with its documentation, is delivered
to all members at least 2 business days before the session. -/
def agendaDeliveryOk (biz : Nat → Bool) (delivered meeting : Nat) : Bool :=
  decide (bizCount biz delivered meeting ≥ 2)

theorem business_notice_implies_calendar (biz : Nat → Bool) (d m : Nat)
    (h : agendaDeliveryOk biz d m = true) : d + 2 ≤ m := by
  simp [agendaDeliveryOk] at h
  have := bizCount_le biz d m
  omega

/-- Delivered on a Saturday (day 3) for a Monday (day 5): 2 calendar days (arts. 41 n.º 2, 48) but 0 business
days (art. 53 n.º 2). -/
theorem weekend_calendar_ok_business_not :
    Law.Prazos.wd 3 = 5 ∧ 3 + 2 ≤ 5 ∧ agendaDeliveryOk Law.Prazos.bizW 3 5 = false := by decide

theorem extraordinary_item_request_before_requisition (biz : Nat → Bool) (c i : Bool) (r conv m req : Nat)
    (hconv : presidentialConvocationOk r conv m = true) (hitem : itemMustBeIncluded biz c i true req m = true) :
    req ≤ r := by
  simp [presidentialConvocationOk] at hconv
  simp [itemMustBeIncluded] at hitem
  have := bizCount_le biz req m
  omega

/-! ## Art. 54: quorum and majority -/

/-- Source: Lei 75/2013 [anexo] art. 54 n.º 1 (vigor 1900-01-01). The organ may meet and deliberate only with the
majority of its legal number of members present. -/
def quorumOk (legal present : Nat) : Bool := decide (2 * present > legal)

theorem quorum_iff_crp (legal present : Nat) : quorumOk legal present = true ↔ Law.Majorias.Votes.quorumCRP legal present := by
  simp [quorumOk, Law.Majorias.Votes.quorumCRP]

/-- Source: Lei 75/2013 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Plurality of votes, abstentions not counted;
in a tie the president's vote decides (`presidentVote`: `some true` in favour, `some false` against, `none`
abstained). -/
def approved (legal present favour against : Nat) (presidentVote : Option Bool) : Bool :=
  quorumOk legal present &&
    (decide (favour > against) || (decide (favour = against) && presidentVote == some true))

theorem single_vote_suffices : approved 7 4 1 0 none = true := by decide

theorem tie_follows_president (L p f : Nat) (hq : quorumOk L p = true) :
    approved L p f f (some true) = true ∧ approved L p f f (some false) = false := by
  simp [approved, hq]

/-- Source: Lei 75/2013 [anexo] art. 54 n.º 4 (vigor 1900-01-01). In a meeting cancelled for lack of quorum, the
absent members get an absence. -/
def absenceMarked (cancelledForNoQuorum absent : Bool) : Bool := cancelledForNoQuorum && absent

/-! ## Arts. 56 – 57: publicity and minutes -/

/-- Source: Lei 75/2013 [anexo] art. 56 n.º 1 (vigor 1900-01-01). The edital is posted during 5 of the 10 days
following the deliberation (`posted i` for day offsets `i = 1 … 10`). -/
def editalOk (posted : Nat → Bool) : Bool :=
  decide (((List.range 10).filter (fun i => posted (i + 1))).length ≥ 5)

/-- Source: Lei 75/2013 [anexo] art. 56 n.º 2 (vigor 1900-01-01). Publication on the website, bulletin and
eligible regional newspapers within the 30 days following the act. -/
def publicationInTime (act published : Nat) : Bool := decide (act ≤ published ∧ published ≤ act + 30)

/-- Source: Lei 75/2013 [anexo] art. 56 n.º 2 a) – e) (vigor 1900-01-01). Eligible newspaper: Portuguese, general
information, periodicity at most fortnightly (`periodDays ≤ 15`), average print run ≥ 1500 copies in the last six
months, not distributed free. -/
def newspaperEligible (portuguese generalInfo : Bool) (periodDays avgRun : Nat) (free : Bool) : Bool :=
  portuguese && generalInfo && decide (periodDays ≤ 15) && decide (avgRun ≥ 1500) && !free

/-- Five consecutive days starting on day 6 still fit the window; starting on day 7 they do not. -/
theorem edital_latest_start :
    editalOk (fun d => 6 ≤ d && d ≤ 10) = true ∧ editalOk (fun d => 7 ≤ d && d ≤ 11) = false := by decide

/-- Source: Lei 75/2013 [anexo] art. 57 n.ºs 3 – 4 (vigor 1900-01-01). A deliberation is effective after its ata
is approved and signed, or after a minuta, approved by the majority of the members present, is signed. -/
def deliberationEffective (ataApproved ataSigned minutaSigned : Bool) (present minutaFavour : Nat) : Bool :=
  (ataApproved && ataSigned) || (minutaSigned && decide (2 * minutaFavour > present))

/-! ## Art. 60: certidões -/

/-- Source: Lei 75/2013 [anexo] art. 60 n.º 2 and art. 137 (vigor 1900-01-01). Certidões of
electoral registration for requisitions of extraordinary sessions are issued by the comissão
recenseadora within 8 days of the request (n.º 3), and not before it. -/
def certidaoInTime (C : Cal) (requested issued : Nat) : Bool :=
  decide (requested ≤ issued) && decide (issued ≤ fimPrazo C requested 8)

/-- Source: Lei 75/2013 [anexo] art. 60 n.º 2 (vigor 1900-01-01). Those certidões are exempt from fees,
emoluments and stamp duty: the charge is zero. -/
def certidaoCharge : Cents := 0

/-! ## Art. 65: leaving an association -/

/-- Source: Lei 75/2013 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Leaving within the 3 years after
joining, the third anniversary included, entails loss of the benefits received and a 2-year ban. -/
def earlyLeave (joined left : Date) : Bool := decide (left ≤ addMonths joined 36)

/-- Source: Lei 75/2013 [anexo] art. 65 n.ºs 1 – 2 (vigor 1900-01-01). Leaving is allowed at any time by plurality
of the deliberative organ; after an early leave, joining another association with the same purpose at `t` is
barred until the end of the second anniversary. -/
def mayJoinSamePurpose (joined left t : Date) : Bool :=
  !earlyLeave joined left || decide (addMonths left 24 < t)

/-- Joined on 10 March 2020: leaving on 10 March 2023 is still early, and on the 11th no longer.
After leaving on 10 March 2022, the ban lasts until the end of 10 March 2024. -/
example : earlyLeave ⟨2020, 3, 10⟩ ⟨2023, 3, 10⟩ = true ∧
    earlyLeave ⟨2020, 3, 10⟩ ⟨2023, 3, 11⟩ = false ∧
    mayJoinSamePurpose ⟨2020, 3, 10⟩ ⟨2022, 3, 10⟩ ⟨2024, 3, 10⟩ = false ∧
    mayJoinSamePurpose ⟨2020, 3, 10⟩ ⟨2022, 3, 10⟩ ⟨2024, 3, 11⟩ = true := by decide

theorem addMonths_years_key_le (t : Date) (k : Nat) (h1 : 1 ≤ t.m) (h2 : t.m ≤ 12) :
    (addMonths t (12 * k)).key ≤ t.key + 10000 * k := by
  have hy : (t.m - 1 + 12 * k) / 12 = k := by omega
  have hm : (t.m - 1 + 12 * k) % 12 + 1 = t.m := by omega
  simp only [addMonths, Date.key, hy, hm]
  have := Nat.min_le_left t.d (Date.daysInMonth (t.y + k) t.m)
  omega

/-- After the fifth anniversary of joining, no ban of art. 65 n.º 2 is left. -/
theorem association_ban_within_five_years (joined left t : Date)
    (hj : 1 ≤ joined.m ∧ joined.m ≤ 12) (hl : 1 ≤ left.m ∧ left.m ≤ 12)
    (ht : (⟨joined.y + 5, joined.m, joined.d⟩ : Date) < t) :
    mayJoinSamePurpose joined left t = true := by
  unfold mayJoinSamePurpose earlyLeave
  by_cases h : left ≤ addMonths joined 36
  · have h1 : (addMonths joined 36).key ≤ joined.key + 30000 :=
      addMonths_years_key_le joined 3 hj.1 hj.2
    have h2 : (addMonths left 24).key ≤ left.key + 20000 :=
      addMonths_years_key_le left 2 hl.1 hl.2
    have h' : addMonths left 24 < t := by
      show Date.key _ < Date.key _
      have h3 : Date.key left ≤ Date.key (addMonths joined 36) := h
      have h4 : Date.key ⟨joined.y + 5, joined.m, joined.d⟩ < Date.key t := ht
      simp only [Date.key] at *
      omega
    simp [h']
  · simp [h]

/-! ## Arts. 70, 74, 77: metropolitan areas -/

/-- Source: Lei 75/2013 [anexo] art. 70 n.ºs 1 – 2 (vigor 1900-01-01). The metropolitan council holds 12 monthly
ordinary meetings a year and extraordinary ones by its president or on requisition of a third of its members. -/
def metroExtraordinaryOk (byPresident : Bool) (requesters members : Nat) : Bool :=
  byPresident || decide (3 * requesters ≥ members)

/-- Source: Lei 75/2013 [anexo] art. 70 n.º 1 (vigor 1900-01-01). Twelve ordinary meetings a year. -/
def metroOrdinaryPerYear : Nat := 12

/-- Source: Lei 75/2013 [anexo] art. 70 n.º 4 (vigor 1900-01-01). The first meeting is within 30 days of the
general municipal elections, convened by the mayor of the municipality with most electors. -/
def metroFirstMeetingOk (election meeting : Nat) : Bool := decide (election < meeting ∧ meeting ≤ election + 30)

/-- Source: Lei 75/2013 [anexo] art. 74 n.ºs 2 – 3 and art. 137 (vigor 1900-01-01). At its first
meeting (`first`), the council fixes the vote between 20 and 45 days later and communicates it to
the AM presidents in the 5 days after the meeting, which is where the content is decided. -/
def metroVoteScheduleOk (C : Cal) (first vote communicated : Nat) : Bool :=
  decide (first + 20 ≤ vote ∧ vote ≤ first + 45 ∧
    first ≤ communicated ∧ communicated ≤ fimPrazo C first 5)

/-- One municipal assembly in the art. 74 vote: electors of the municipality, elected members with a vote,
votes cast, favourable votes. -/
structure AMVote where
  electors : Nat
  members : Nat
  cast : Nat
  fav : Nat

/-- Common denominator: product of the assemblies' sizes. -/
def prodMembers (l : List AMVote) : Nat := l.foldr (fun x acc => x.members * acc) 1

/-- Source: Lei 75/2013 [anexo] art. 74 n.º 8 (vigor 1900-01-01). Favourable votes weighted by electors / members,
summed globally, scaled by the common denominator `D`. -/
def weightedFav (l : List AMVote) (D : Nat) : Nat :=
  l.foldr (fun x acc => x.fav * x.electors * (D / x.members) + acc) 0

def totalElectors (l : List AMVote) : Nat := l.foldr (fun x acc => x.electors + acc) 0

/-- Source: Lei 75/2013 [anexo] art. 74 n.º 7 (vigor 1900-01-01). The list is elected if it has the majority of
votes in at least half of the assemblies and those votes represent the majority of the electors of all the
municipalities (weighted as in n.º 8). Secret ballot under pain of nullity (n.º 6). -/
def metroListElected (l : List AMVote) (secret : Bool) : Bool :=
  secret &&
  decide (2 * (l.filter (fun x => decide (2 * x.fav > x.cast))).length ≥ l.length) &&
  decide (2 * weightedFav l (prodMembers l) > prodMembers l * totalElectors l)

/-- Majority in one of two assemblies (the large one) suffices: "metade", not "maioria", of the assemblies. -/
theorem elected_majority_in_half :
    metroListElected [⟨500000, 50, 50, 40⟩, ⟨20000, 20, 20, 0⟩] true = true := by decide

/-- Majorities in two of three small assemblies, but the weighted votes fall short. -/
theorem majorities_but_weighted_fails :
    metroListElected [⟨20000, 20, 20, 15⟩, ⟨20000, 20, 20, 15⟩, ⟨500000, 50, 50, 10⟩] true = false := by decide

/-- A weighted majority from one large assembly, with majority in only one of three. -/
theorem weighted_but_too_few_assemblies :
    metroListElected [⟨20000, 20, 20, 0⟩, ⟨20000, 20, 20, 0⟩, ⟨500000, 50, 50, 50⟩] true = false := by decide

/-- Source: Lei 75/2013 [anexo] art. 77 n.º 1 (vigor 1900-01-01). First secretary: base pay of 45 %
of the President of the Republic's (`prPay`), exact, in 10⁻⁵ cent. The representation is
`representationRate`. -/
def firstSecretaryPay (prPay : Cents) : Int := scaled prPay 45000

/-- Source: Lei 75/2013 [anexo] art. 77 n.º 3 (vigor 1900-01-01). Representation: 30 % (first secretary) and
20 % (metropolitan secretaries) of their base pay (rates in milli-percent). -/
def representationRate (firstSecretary : Bool) : Rate := if firstSecretary then 30000 else 20000

/-- Source: Lei 75/2013 [anexo] art. 77 n.º 2 (vigor 1900-01-01). Metropolitan secretary: base pay of a full-time
exclusive vereador of a municipality with more than 10 000 and fewer than 40 000 electors (`vereadorPay`). -/
def metroSecretaryPay (vereadorPay : Cents) : Cents := vereadorPay

/-- Source: Lei 75/2013 [anexo] art. 77 n.ºs 4 – 5 (vigor 1900-01-01). The council decides by unanimity the number
of paid metropolitan secretaries, never fewer than two (the first secretary is always paid). -/
def paidSecretariesOk (unanimous : Bool) (paid : Nat) : Bool := unanimous && decide (paid ≥ 2)

/-! ## Arts. 80, 83, 89, 94: intermunicipal communities -/

/-- Source: Lei 75/2013 [anexo] art. 80 n.º 5 (vigor 1900-01-01). A CIM needs at least 5 municipalities and a
total population of at least 85 000. -/
def cimViable (municipalities population : Nat) : Bool := decide (municipalities ≥ 5 ∧ population ≥ 85000)

/-- Source: Lei 75/2013 [anexo] art. 80 n.º 4 (vigor 1900-01-01). A municipality of a territorial unit with an
existing CIM joins it by câmara deliberation approved by its AM, without the other municipalities' consent. -/
def cimAdhesion (sameUnit camaraDeliberation amApproval communicated : Bool) : Bool :=
  sameUnit && camaraDeliberation && amApproval && communicated

/-- Source: Lei 75/2013 [anexo] art. 83 n.º 1 (vigor 1900-01-01). Members each AM elects to the intermunicipal
assembly: 2 (≤ 10 000 electors), 4 (10 001 – 50 000), 6 (50 001 – 100 000), 8 (more). -/
def interSeats (electors : Nat) : Nat :=
  if electors ≤ 10000 then 2 else if electors ≤ 50000 then 4 else if electors ≤ 100000 then 6 else 8

/-- Source: Lei 75/2013 [anexo] art. 83 n.º 3 (vigor 1900-01-01). Seats per list inside one AM by the Hondt method
(`Law.Eleicoes.Hondt.seatsL`). -/
def interSeatsByList (electors : Nat) (votes : List Nat) : List Nat :=
  Law.Eleicoes.Hondt.seatsL votes (interSeats electors)

/-- Source: Lei 75/2013 [anexo] art. 83 n.º 2 (vigor 1900-01-01). A list has at most the number of seats as
candidates and at least one substitute. -/
def interListOk (electors candidates substitutes : Nat) : Bool :=
  decide (candidates ≤ interSeats electors ∧ substitutes ≥ 1)

/-- Source: Lei 75/2013 [anexo] art. 83 n.º 4 (vigor 1900-01-01). Two ordinary meetings a year. -/
def interAssemblyOrdinaryPerYear : Nat := 2

theorem interSeats_mono (a b : Nat) (h : a ≤ b) : interSeats a ≤ interSeats b := by
  unfold interSeats; split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

example : interSeatsByList 30000 [1200, 700, 300] = [3, 1, 0] := by decide +kernel

/-- Source: Lei 75/2013 [anexo] art. 89 n.ºs 1 – 2 (vigor 1900-01-01). The intermunicipal council: 12 monthly
ordinary meetings; extraordinary by its president or a third of its members. -/
def interExtraordinaryOk (byPresident : Bool) (requesters members : Nat) : Bool :=
  byPresident || decide (3 * requesters ≥ members)

/-- Source: Lei 75/2013 [anexo] art. 89 n.º 4 (vigor 1900-01-01). First meeting within 30 days of the general
municipal elections. -/
def interFirstMeetingOk (election meeting : Nat) : Bool := decide (election < meeting ∧ meeting ≤ election + 30)

/-- Source: Lei 75/2013 [anexo] art. 94 n.ºs 2 – 3 (vigor 1900-01-01). The intermunicipal assembly votes the list
on one of the 30 days after the council's communication, by secret ballot (otherwise null). -/
def interVoteOk (communicated vote : Nat) (secret : Bool) : Bool :=
  secret && decide (communicated < vote ∧ vote ≤ communicated + 30)

end Law.Acts.Lei_75_2013.P020
