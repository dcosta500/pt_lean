import Law.Common
import Law.Coimas.Ambiente
import Law.Prazos.Auxiliares

/-!
# DL 96/2013 (regime jurídico das ações de arborização e rearborização), arts. 3, 3-A, 4, 5, 9, 10, 11,
# 12-A, 13, 14, 15, 17, 18, 23

## Articles formalized (text from `data/dre.sqlite3`, `DL 96/2013 [corpo]`)
* 3 (definitions): arborização / rearborização by forest occupation in the last 10 years; «povoamento
  florestal» (≥ 0,5 ha, width ≥ 20 m, trees > 5 m attained or attainable, cover ≥ 10 %).
* 3-A (eucalyptus): ban on arborização (n.º 3) with the cumulative exception of n.º 5 and the n.º 6 condition on
  c); rearborização only on a previous pure or mixed-dominant eucalyptus stand (n.º 4); priority of holdings
  > 100 ha (n.º 2); 15-day communication (n.º 8).
* 4 (autorização): ICNF vs municipal competence (n.ºs 1–2), two-year validity (n.º 3), start/conclusion
  communications (n.º 4), 45-day decision period (n.º 5).
* 5 (comunicação prévia): conditions of n.º 1 a) i)–v) and b), exclusion of n.º 2, addressee, 45-day
  antecedence (n.º 3), two-year execution window (n.º 4), communications (n.º 5).
* 9 (consultas): mandatory consultation of the CCDR in REN and of the municipal councils, binding
  municipal opinions, no fees, 20 days with silence = concordância.
* 10 (decisão): n.º 5 (random check of 20 % of comunicações prévias, rejection within 45 days).
* 11 (deferimento tácito): 60 days with suspension (n.ºs 1–3) and the four exclusions (n.º 4).
* 12-A, 13, 14: uprooting order (≤ 180 days), reconstitution (decision within 6 months of knowledge, at most
  2 years, uprooting within 180 days), substitution by the ICNF, programa de recuperação (45-day decision with
  the art. 11 n.ºs 2–3 suspensions), and the "nos 15 dias anteriores / após" communications.
* 15 (contraordenações): the 13 offences, all *leve* under Lei 50/2006 (frames imported from
  `Law.Coimas.Ambiente.t15`), attempt (n.º 3: both limits halved), 180-day aggravation (n.º 5) and reincidência
  (n.º 6) doubling the minimum.
* 17 n.º 3 (autos sent within 5 days), 18 (10/20/10/25/35 % split), 23 (entry into force 90 days after the
  publication of 2013-07-19).

## Modelling choices and readings
* These also refuse an act dated before the event that starts the period: `commExecOk` (art. 5
  n.º 4) and `autoTimely` (art. 17 n.º 3).
* Areas in m² (0,5 ha = 5 000, 2 ha = 20 000, 10 ha = 100 000, 100 ha = 1 000 000); heights in cm; cover in %.
* Periods in days are day numbers (`Date.toDays`). The act has no counting rule of its own. The
  national calendar has no municipal or regional holidays.
* Decisions, opinions and rejections (arts. 4 n.º 5, 9 n.º 4, 10 n.º 5, 11, 14 n.º 4) are working
  days (`prazoUtil`; CPA, art. 87 b) and c)). The suspensions of art. 11 n.ºs 2-3 are days removed
  from the count, for the 45 days of art. 4 n.º 5 as for the 60: by n.º 3 it is the procedure that
  is suspended. The six months of art. 13 n.º 2 end on a day of open services (CPA, art. 87 f)).
* Art. 5 n.º 3: the 45 days before the action are working days, as those that the ICNF has to
  reject the communication (art. 10 n.º 5). The other reading: consecutive days, and then the
  action could begin before the ICNF has decided.
* Consecutive days, whose end passes from a Sunday or holiday (Código Civil, arts. 279 e) and 296,
  `fimCorrido`): the communications of the conclusion, the autos of art. 17 n.º 3, and the 180 days
  and two years of arts. 12-A and 13, which are time for works on the land. The other reading of
  the 180 days, of the communications and of the autos: working days, as in the procedure. «15
  dias» are 15 days; the other reading is two weeks (Código Civil, art. 279 d)).
* Arts. 12-A and 13: the periods to act run from the notification, since an act that imposes duties
  counts for the addressee only from then on (CPA, art. 160).
* The 10 and 15 days before the start of an action (arts. 4 n.º 4, 5 n.º 5, 12-A n.º 4, 13 n.º 7
  and 14 n.º 7) are consecutive and do not pass: they only announce it, and no decision of the ICNF
  depends on them, unlike the 45 days of art. 5 n.º 3. The other reading: working days, as those.
* The two years of arts. 4 n.º 3 and 5 n.º 4 are a validity, and do not pass.
* Art. 14 n.º 5: the deadline that the ICNF sets to present the programme passes to a day of open
  services, as the others of the procedure. The other reading: the ICNF names the very day.
* Art. 11 n.º 1: the silence is read by the day of the decision, as the article says «não forem
  decididos». The other reading: by the sending of the notification, up to the first working day
  after the end (CPA, art. 130 n.º 2).
* Art. 5 n.º 1 a) iv) "salvo nos casos em que se trate de eucalipto": reading A (default) = a change of the
  dominant species is allowed when the species previously installed is eucalyptus (conversion away from it);
  reading B = when the new species is eucalyptus. `iv_readingB_dead`: under B the "salvo" can never lead to a
  comunicação prévia, because n.º 2 excludes every eucalyptus rearborização (art. 3-A n.º 4); so A is the
  reading that gives the clause effect.
* Art. 9 n.º 4: a late opinion is disregarded (concordância is presumed after the 20 days, and not
  before).
* Art. 10 n.º 5 "20 %" read as a floor on the sample.
* Art. 15 n.ºs 5 and 6 cumulate (minimum ×4 when both apply); n.º 5 applies to the offences on ICNF decisions
  under arts. 12-A, 13, 14 (alíneas d), e), f), m)). Five years «não tenham decorrido» up to the
  end of the corresponding day (Código Civil, arts. 279 c) and 296), so a new decision on that day
  still counts.
* Art. 15 n.º 3: an attempt needs the decision to commit the offence (DL 433/1982, art. 12 n.º 1),
  so there is none with negligence.
* Art. 23: "90 dias após a sua publicação" read as the 90th day after 2013-07-19.

## Findings
* `comm_unsanctioned_iff`, `g_cites_no_duty`: art. 15 n.º 1 g) punishes failure to communicate «no n.º 6 do
  artigo 13.º», but art. 13 n.º 6 is the execução fiscal rule; the communication duty is in art. 13 n.º 7.
  In Lei 77/2017 [anexo] the duty was art. 13 n.º 6; in DL 12/2019 [anexo] it is n.º 7, and g) still
  cites n.º 6. The wrong number does not show that the duty has no offence: g) itself describes the
  conduct («A falta de comunicação do início e da conclusão da execução das ações»). Counting only
  the numbers cited, art. 13 n.º 7 is the one duty left out (12-A n.º 4 falls under m)).

## Notes (not findings)
* `decision_due_before_tacit`: withdrawn as a finding. By art. 4 n.º 5 the requests «são decididos
  no prazo de 45 dias», and by art. 11 n.º 1 those «que não forem decididos no prazo de 60 dias» are
  tacitly approved. The first is the period to decide and the second gives the silence an effect;
  whoever decides in 45 days meets both.
* Art. 15 n.º 1 b) «executadas fora do prazo referido no n.º 3 do artigo 5.º»: n.º 3 is the 45-day antecedence,
  the two-year execution period is n.º 4; executing early is still "fora do prazo" and executing after two years
  is an action with no valid communication (first half of b)), so no rule is lost.
* Art. 15 n.º 6 still cites "n.ºs 1 e 2" though n.º 2 is revoked (harmless). `ambiente_recid_never_leve`: Lei
  50/2006 art. 26 never applies to these (all leve) offences, so n.º 6 is their only recidivism rule.
* `comm_regimes_differ`, `comm_both_iff`: arts. 4 n.º 4 / 5 n.º 5 ("até 10 dias antes") and 12-A n.º 4 / 13 n.º
  7 / 14 n.º 7 ("nos 15 dias anteriores") use different start-communication rules; only a communication 10–15
  days before satisfies both.
* Art. 14 n.º 5 cites the decision «referida no n.º 4 do artigo anterior». Today it is in n.º 5 of
  art. 13; n.º 4 is the substitution. The text describes the decision, so nothing changes.
* Art. 11 n.º 4 b) excludes tacit approval only for *arborizações* ≥ 10 ha (`rearb_large_tacit`).
* A small eucalyptus *arborização* meeting art. 5 n.º 1 a) is literally within art. 5 (n.º 2 excludes only
  rearborizações) although art. 4 n.º 1 f) lists it; art. 3-A n.º 5 c) and n.º 7 require an authorized
  compensation project anyway (art. 6 dispensations not modelled).
* `frame15_nonempty`, `frame15_ratio`: with attempt, n.º 5 and n.º 6 together the frames never invert; the
  tightest is leve/coletiva/dolo with both doublings (24 000 € to 36 000 €, 3·min = 2·max).
* `shares_rounding`, `shares_loss_4`: art. 18 does not say how to round; truncation loses at most 4 cents.

## Left out
Art. 3-A n.ºs 1, 7, 9, 10, art. 10 n.ºs 1–4 and art. 17 n.ºs 1, 2, 4 (competence and criteria, judgment); the
contents of the compensation projects (art. 3-B); art. 6 (dispensations). Art. 20 triaged (spent 2013 deadline).
-/

namespace Law.Acts.DL_96_2013.P007

open Law
open Law.Coimas.Ambiente (Grav Who Cul Frame t15 recid15)
open Law.Prazos (addC addC_strict addMonths calendario ccOpen passaFim roll)

/-! ## Counting -/

/-- Last of `n` working days after day `s`, without the days on which the procedure is suspended.
It is itself a working day, so it does not pass.
Source: DL 4/2015 [anexo] art. 87 b), c) (vigor 1900-01-01). -/
def prazoUtil (susp : Nat → Bool) (s n : Nat) : Nat :=
  addC (fun d => calendario.biz d && !susp d) s n

/-- Last of `n` consecutive days after day `s`, passed from a Sunday or holiday.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def fimCorrido (s n : Nat) : Nat := roll (ccOpen calendario) (s + n)

/-- No suspension. -/
def semSuspensao : Nat → Bool := fun _ => false

/-! ## Article 3 — definitions -/

inductive Kind | arborizacao | rearborizacao
  deriving DecidableEq, Repr

/-- Source: DL 96/2013 [corpo] art. 3 a), c) (vigor 2018-01-01). Arborização on land "que não tenham sido
ocupados por floresta nos últimos 10 anos", rearborização on land that was. -/
def kindOf (forestedLast10y : Bool) : Kind := if forestedLast10y then .rearborizacao else .arborizacao

structure Stand where
  areaM2 : Nat
  widthM : Nat
  heightCm : Nat   -- height attained or attainable by the trees
  coverPct : Nat
  deriving Repr

/-- Source: DL 96/2013 [corpo] art. 3 b) (vigor 2018-01-01). «Povoamento florestal»: area ≥ 0,5 ha, width
≥ 20 m, trees that reached or can reach a height "superior a 5 metros", cover ≥ 10 %. -/
def isPovoamento (s : Stand) : Bool :=
  decide (5000 ≤ s.areaM2) && decide (20 ≤ s.widthM) && decide (500 < s.heightCm) && decide (10 ≤ s.coverPct)

/-! ## The action and its site -/

structure Site where
  kind : Kind
  areaM2 : Nat
  protectedArea : Bool    -- inside (even partially) RNAP or Rede Natura 2000
  regimeFlorestal : Bool
  icnfManaged : Bool
  multiMunicipal : Bool
  municipalGTF : Bool     -- the municipality has a gabinete técnico florestal
  eucalyptus : Bool
  dominantChanged : Bool  -- rearborização changes the dominant species
  prevEucalyptus : Bool   -- the dominant species previously installed is eucalyptus
  prevEucStand : Bool     -- previous occupation: pure or mixed-dominant eucalyptus stand (IFN)
  inApprovedPGF : Bool    -- art. 5 n.º 1 b)
  deriving DecidableEq, Repr

/-! ## Article 3-A — eucalyptus -/

structure EucArb where
  agricultural : Bool
  forestAptitude : Bool
  irrigated : Bool
  compensationProject : Bool
  pdmIncorporated : Bool    -- n.º 6: DL 16/2009 art. 11 n.º 2 complied with
  concelhoBelowProf : Bool
  noExcessivePatch : Bool
  deriving Repr

/-- Source: DL 96/2013 [corpo] art. 3-A n.ºs 3–6 (vigor 2019-01-22). Eucalyptus arborização is banned (n.º 3)
except outside RNAP, Natura 2000 and regime florestal under the cumulative conditions a)–e) of n.º 5, c) only
after the PROF were incorporated in the PDM (n.º 6). Rearborização only when the previous occupation was a pure
or mixed-dominant eucalyptus stand (n.º 4). -/
def eucPermitted (s : Site) (e : EucArb) : Bool :=
  match s.kind with
  | .arborizacao =>
      !s.protectedArea && !s.regimeFlorestal && !e.agricultural && e.forestAptitude && !e.irrigated &&
      e.compensationProject && e.pdmIncorporated && e.concelhoBelowProf && e.noExcessivePatch
  | .rearborizacao => s.prevEucStand

/-- Source: DL 96/2013 [corpo] art. 3-A n.º 2 (vigor 2019-01-22). If the IFN shows the eucalyptus area above
the ENF values, the reduction acts "prioritariamente nas explorações com dimensão superior a 100 ha". -/
def priorityHolding (ifnAboveEnf : Bool) (holdingM2 : Nat) : Bool := ifnAboveEnf && decide (1000000 < holdingM2)

/-- Source: DL 96/2013 [corpo] art. 3-A n.º 8 (vigor 2019-01-22). Conclusion of the compensation actions
communicated "no prazo máximo de 15 dias após a execução". -/
def compCommOk (executedDay commDay : Nat) : Bool :=
  decide (executedDay ≤ commDay) && decide (commDay ≤ fimCorrido executedDay 15)

/-! ## Article 4 — autorização -/

inductive Authority | icnf | municipio
  deriving DecidableEq, Repr

/-- Source: DL 96/2013 [corpo] art. 4 n.ºs 1–2 (vigor 2020-12-28). ICNF authorization in RNAP/Natura 2000 (a),
regime florestal (b), ICNF-managed areas (c), several municipalities (d), a municipality without GTF (e), or with
eucalyptus (f); otherwise authorization by the municipality (which then has a GTF). -/
def authAuthority (s : Site) : Authority :=
  if s.protectedArea || s.regimeFlorestal || s.icnfManaged || s.multiMunicipal || !s.municipalGTF || s.eucalyptus
  then .icnf else .municipio

/-- Source: DL 96/2013 [corpo] art. 4 n.º 3 (vigor 2020-12-28). Valid "pelo período de dois anos" from the
notification or from the date of tacit approval (art. 11). A validity: its end does not pass. -/
def authValid (start t : Date) : Bool := decide (start ≤ t) && decide (t ≤ addMonths start 24)

/-- Source: DL 96/2013 [corpo] art. 4 n.º 4 (vigor 2020-12-28); DL 96/2013 [corpo] art. 5 n.º 5 (vigor
2020-12-28). Start communicated "até 10 dias antes do início". -/
def startCommOk (commDay startDay : Nat) : Bool := decide (commDay + 10 ≤ startDay)

/-- Source: DL 96/2013 [corpo] art. 4 n.º 4 (vigor 2020-12-28); DL 96/2013 [corpo] art. 5 n.º 5 (vigor
2020-12-28). Conclusion communicated "nos 15 dias após a sua conclusão" (also 12-A n.º 4, 13 n.º 7, 14 n.º 7). -/
def endCommOk (endDay commDay : Nat) : Bool :=
  decide (endDay ≤ commDay) && decide (commDay ≤ fimCorrido endDay 15)

/-- Concluded on 28 February 2026: the 15th day is a Sunday, so 16 March is in time. -/
example : [16, 17].map (fun d => endCommOk (Date.toDays ⟨2026, 2, 28⟩) (Date.toDays ⟨2026, 3, d⟩)) =
    [true, false] := by decide +kernel

/-- Source: DL 96/2013 [corpo] art. 4 n.º 5 (vigor 2020-12-28). Requests "decididos no prazo de 45 dias contados
a partir da respetiva apresentação", without the days `susp` on which the procedure is suspended
(art. 11 n.º 3). -/
def authDecisionDue (susp : Nat → Bool) (sub : Nat) : Nat := prazoUtil susp sub 45

/-! ## Article 5 — comunicação prévia -/

/-- Source: DL 96/2013 [corpo] art. 5 n.º 1 a) i)–v) (vigor 2020-12-28). Area < 2 ha; not even partly in
RNAP/Natura 2000; not in regime florestal; a rearborização does not change the dominant species "salvo nos casos
em que se trate de eucalipto" (`ivB = false`: previous species eucalyptus; `true`: new species eucalyptus); one
municipality. -/
def commCondA (ivB : Bool) (s : Site) : Bool :=
  decide (s.areaM2 < 20000) && !s.protectedArea && !s.regimeFlorestal &&
  (s.kind == .arborizacao || !s.dominantChanged || (if ivB then s.eucalyptus else s.prevEucalyptus)) &&
  !s.multiMunicipal

/-- Source: DL 96/2013 [corpo] art. 5 n.º 1 b), n.º 2 (vigor 2020-12-28). Also admissible when foreseen in an
approved PGF; never in the cases of art. 3-A n.º 4 (eucalyptus rearborização), which go to art. 4. -/
def commRoute (ivB : Bool) (s : Site) : Bool :=
  !(s.kind == .rearborizacao && s.eucalyptus) && (commCondA ivB s || s.inApprovedPGF)

inductive Route | comunicacao (to : Authority) | autorizacao (by_ : Authority)
  deriving DecidableEq, Repr

/-- Source: DL 96/2013 [corpo] art. 5 n.º 1 (vigor 2020-12-28). The communication goes to the municipality
"quando disponha de um gabinete técnico florestal, ou ao ICNF, I. P., nos restantes casos"; otherwise art. 4. -/
def route (ivB : Bool) (s : Site) : Route :=
  if commRoute ivB s then .comunicacao (if s.municipalGTF then .municipio else .icnf)
  else .autorizacao (authAuthority s)

/-- Source: DL 96/2013 [corpo] art. 5 n.º 3 (vigor 2020-12-28). "antecedência mínima de 45 dias".
In working days (see the header). -/
def commStartOk (subDay startDay : Nat) : Bool :=
  decide (prazoUtil semSuspensao subDay 45 ≤ startDay)

/-- Source: DL 96/2013 [corpo] art. 5 n.º 4 (vigor 2020-12-28). Executed "no prazo de dois anos a contar da data
da sua apresentação sob pena de ser necessário submeter novo pedido". `false` = new request needed.
The two years do not pass. -/
def commExecOk (sub endExec : Date) : Bool :=
  decide (sub ≤ endExec) && decide (endExec ≤ addMonths sub 24)

/-- Under reading B of art. 5 n.º 1 a) iv) the "salvo" clause never yields a comunicação prévia: a changed-species
rearborização admitted only thanks to it is eucalyptus, hence excluded by n.º 2. -/
theorem iv_readingB_dead (s : Site) (hk : s.kind = .rearborizacao) (hc : s.dominantChanged = true)
    (hp : s.inApprovedPGF = false) : commRoute true s = false := by
  cases s; simp_all [commRoute, commCondA]

/-- Reading A gives the clause effect: a small conversion away from eucalyptus goes by comunicação prévia. -/
theorem iv_readingA_live :
    let s : Site := ⟨.rearborizacao, 10000, false, false, false, false, true, false, true, true, true, false⟩
    route false s = .comunicacao .municipio ∧ route true s = .autorizacao .municipio := by decide

/-! ## Article 9 — consultations -/

inductive Opinion | favourable | unfavourable
  deriving DecidableEq, Repr

/-- Who must be consulted, and with what force. -/
structure Consulta where
  ccdr : Bool
  camaras : Bool
  camarasVinculam : Bool
  taxa : Cents
  deriving DecidableEq

/-- Source: DL 96/2013 [corpo] art. 9 n.ºs 1–3 (vigor 2020-12-28). The CCDR must be consulted in REN
areas and the municipal councils on what is in their powers; the opinions of these bind in forest
spaces on matters of the PDM; no fees. -/
def consulta (inREN municipalMatter forestSpace matterInPDM : Bool) : Consulta :=
  ⟨inREN, municipalMatter, municipalMatter && forestSpace && matterInPDM, 0⟩

/-- Source: DL 96/2013 [corpo] art. 9 n.º 4 (vigor 2020-12-28). The opinion as it stands on day
`hoje`: the one issued within 20 days of the request, or «concordância» once they are over. `none`
while the period runs. -/
def effectiveOpinion (requested : Nat) (issued : Option (Nat × Opinion)) (hoje : Nat) :
    Option Opinion :=
  let fim := prazoUtil semSuspensao requested 20
  match issued.filter fun p => decide (p.1 ≤ fim ∧ p.1 ≤ hoje) with
  | some p => some p.2
  | none => if fim < hoje then some .favourable else none

/-- Asked on 2 March 2026, and no opinion: concordância only after 30 March. -/
example : [2, 30, 31].map (fun d => effectiveOpinion (Date.toDays ⟨2026, 3, 2⟩) none
    (Date.toDays ⟨2026, 3, d⟩)) = [none, none, some .favourable] := by decide +kernel

/-! ## Article 10 — random check of comunicações prévias -/

/-- Source: DL 96/2013 [corpo] art. 10 n.º 5 (vigor 2020-12-28). ICNF checks at random "20 % das comunicações
prévias" (`k` of `n`) and rejects "no prazo máximo de 45 dias" (returns the sample check and the last day). -/
def randomCheck (n k sub : Nat) : Bool × Nat :=
  (decide (n ≤ 5 * k), prazoUtil semSuspensao sub 45)

/-- Communicated on 2 March 2026: the action may begin on 6 May, the last day of the rejection, and
not before. -/
example : commStartOk (Date.toDays ⟨2026, 3, 2⟩) (Date.toDays ⟨2026, 5, 6⟩) = true ∧
    commStartOk (Date.toDays ⟨2026, 3, 2⟩) (Date.toDays ⟨2026, 5, 5⟩) = false := by
  decide +kernel

/-! ## Article 11 — tacit approval -/

/-- Source: DL 96/2013 [corpo] art. 11 n.º 4 (vigor 2020-12-28). No tacit approval for eucalyptus (a),
"arborização" of 10 ha or more (b), RNAP/Natura 2000 (c), regime florestal (d). -/
def tacitExcluded (s : Site) : Bool :=
  s.eucalyptus || (s.kind == .arborizacao && decide (100000 ≤ s.areaM2)) || s.protectedArea || s.regimeFlorestal

/-- Source: DL 96/2013 [corpo] art. 11 n.ºs 1–3 (vigor 2020-12-28). Last day of the 60-day period from the
submission, not counting the suspension days `susp` (regularisation requests, audiência prévia). -/
def tacitDay (susp : Nat → Bool) (sub : Nat) : Nat := prazoUtil susp sub 60

/-- Source: DL 96/2013 [corpo] art. 11 n.ºs 1, 4 (vigor 2020-12-28). Tacitly approved on `today` if not excluded
and no decision was taken within the period. -/
def tacitApproved (susp : Nat → Bool) (s : Site) (sub : Nat) (decidedOn : Option Nat)
    (today : Nat) : Bool :=
  !tacitExcluded s && decide (tacitDay susp sub < today) &&
    (match decidedOn with | none => true | some d => decide (tacitDay susp sub < d))

/-- Asked on 2 March 2026, without suspensions: the silence approves after 27 May. -/
example : tacitDay semSuspensao (Date.toDays ⟨2026, 3, 2⟩) = Date.toDays ⟨2026, 5, 27⟩ := by
  decide +kernel

/-- The 45 days of art. 4 n.º 5 always end strictly before the tacit approval of art. 11 (60 days),
with the same suspensions. Not a conflict: one is the period to decide, the other gives the silence
an effect. -/
theorem decision_due_before_tacit (susp : Nat → Bool) (sub : Nat) :
    authDecisionDue susp sub < tacitDay susp sub :=
  addC_strict _ sub (by decide)

/-- Hence on the day after the art. 4 deadline no tacit act exists yet, whatever the outcome. -/
theorem overdue_but_no_tacit (susp : Nat → Bool) (s : Site) (sub : Nat) :
    tacitApproved susp s sub none (authDecisionDue susp sub + 1) = false := by
  have := decision_due_before_tacit susp sub
  simp [tacitApproved]
  intro _
  omega

/-- Art. 11 n.º 4 b) covers only arborizações: a 10 ha rearborização can be tacitly approved. -/
theorem rearb_large_tacit :
    let r : Site := ⟨.rearborizacao, 100000, false, false, false, false, true, false, false, false, false, false⟩
    tacitExcluded r = false ∧ tacitExcluded { r with kind := .arborizacao } = true := by decide

/-! ## Articles 12-A, 13, 14 — uprooting, reconstitution, recovery -/

/-- Source: DL 96/2013 [corpo] art. 12-A n.º 1 (vigor 2019-01-22); DL 96/2013 [corpo] art. 13 n.º 1 (vigor
2019-01-22). Grounds: not authorised / no valid comunicação prévia (a), non-conformity with the authorisation or
its conditions (b), or with the comunicação prévia (c). -/
def irregular (unauthorised nonConfAuth nonConfComm : Bool) : Bool := unauthorised || nonConfAuth || nonConfComm

/-- Source: DL 96/2013 [corpo] art. 12-A n.º 1 (vigor 2019-01-22). The ICNF board may order uprooting "a cumprir
num prazo máximo de 180 dias". -/
def uprootOrderOk (grounds : Bool) (periodDays : Nat) : Bool := grounds && decide (periodDays ≤ 180)

/-- If the holders do not act within the period, counted from the notification of the order, the
ICNF may substitute them at their cost (unpaid costs: execução fiscal). `doneOn` is the day on
which the whole duty was fulfilled: the uprooting and removal in art. 12-A; in art. 13 the
reconstitution of the previous situation, of which the uprooting is only a part (n.º 7). Once it
is fulfilled there is nothing to substitute, even if it came late: the delay is an offence (art.
15 n.º 1 d) and m)), aggravated only after 180 days (n.º 5).
Source: DL 96/2013 [corpo] art. 12-A n.ºs 2–3 (vigor 2019-01-22); DL 96/2013 [corpo] art. 13 n.ºs 4,
6 (vigor 2019-01-22). -/
def maySubstitute (notifiedDay periodDays : Nat) (doneOn : Option Nat) (today : Nat) : Bool :=
  decide (fimCorrido notifiedDay periodDays < today) && !doneOn.any fun d => decide (d ≤ today)

/-- Order notified on 24 February 2026, with 180 days: the last one is a Sunday, so the ICNF may act
from 25 August, unless the duty was fulfilled in the meantime. -/
example :
    let ordem := Date.toDays ⟨2026, 2, 24⟩
    let agosto (d : Nat) := Date.toDays ⟨2026, 8, d⟩
    maySubstitute ordem 180 none (agosto 24) = false ∧
    maySubstitute ordem 180 none (agosto 25) = true ∧
    maySubstitute ordem 180 (some (agosto 28)) (agosto 31) = false := by decide +kernel

/-- Source: DL 96/2013 [corpo] art. 12-A n.º 4 (vigor 2019-01-22); DL 96/2013 [corpo] art. 13 n.º 7 (vigor
2019-01-22); DL 96/2013 [corpo] art. 14 n.º 7 (vigor 2019-01-22). Start communicated "nos 15 dias anteriores". -/
def windowStartCommOk (commDay startDay : Nat) : Bool := decide (startDay ≤ commDay + 15) && decide (commDay < startDay)

/-- What art. 13 n.ºs 2 and 3 set for a reconstitution. -/
structure Reconstituicao where
  decididaATempo : Bool
  fimReconstituicao : Date
  fimArranque : Date
  deriving DecidableEq

/-- Source: DL 96/2013 [corpo] art. 13 n.ºs 2–3 (vigor 2019-01-22). Decided within six months of
knowledge; the reconstitution within two years and the uprooting within 180 days, both from the
notification. -/
def reconstituicao (knowledge decision notified : Date) : Reconstituicao where
  decididaATempo :=
    decide (decision.toDays ≤ roll calendario.opn (addMonths knowledge 6).toDays)
  fimReconstituicao := passaFim (addMonths notified 24)
  fimArranque := Date.ofDays (fimCorrido notified.toDays 180)

/-- Facts known on 31 August 2025: the six months end on a Saturday, so a decision of 2 March 2026
is in time. Notified on 20 March, the uprooting goes until 16 September. -/
example : reconstituicao ⟨2025, 8, 31⟩ ⟨2026, 3, 2⟩ ⟨2026, 3, 20⟩ =
      ⟨true, ⟨2028, 3, 20⟩, ⟨2026, 9, 16⟩⟩ ∧
    (reconstituicao ⟨2025, 8, 31⟩ ⟨2026, 3, 3⟩ ⟨2026, 3, 20⟩).decididaATempo = false := by
  decide +kernel

inductive Remedy | reconstituicao | programaRecuperacao
  deriving DecidableEq, Repr

/-- Source: DL 96/2013 [corpo] art. 13 n.º 5 (vigor 2019-01-22). If the ICNF finds, with reasons, that
reconstitution is not justified, it may require a programa de recuperação instead. -/
def remedy (reconstitutionNotJustified : Bool) : Remedy :=
  if reconstitutionNotJustified then .programaRecuperacao else .reconstituicao

/-- Source: DL 96/2013 [corpo] art. 14 n.ºs 4–5 (vigor 2019-01-22). Programme decided "no prazo máximo de 45
dias" with the art. 11 n.ºs 2–3 suspensions; submitted within the deadline set by the ICNF. -/
def recoveryProgramme (susp : Nat → Bool) (sub icnfDeadline : Nat) : Bool × Nat :=
  (decide (sub ≤ roll calendario.opn icnfDeadline), prazoUtil susp sub 45)

/-- The two start-communication rules differ in both directions. -/
theorem comm_regimes_differ (st : Nat) (h : 20 ≤ st) :
    startCommOk (st - 20) st = true ∧ windowStartCommOk (st - 20) st = false ∧
    windowStartCommOk (st - 5) st = true ∧ startCommOk (st - 5) st = false := by
  simp [startCommOk, windowStartCommOk]; omega

/-- Only a communication 10 to 15 days before the start satisfies both. -/
theorem comm_both_iff (cd st : Nat) :
    (startCommOk cd st && windowStartCommOk cd st) = true ↔ (st ≤ cd + 15 ∧ cd + 10 ≤ st) := by
  simp [startCommOk, windowStartCommOk]; omega

/-! ## Article 15 — offences and coimas -/

inductive Offence | a | b | c | d | e | f | g | h | i | j | l | m | n
  deriving DecidableEq, Repr

/-- Source: DL 96/2013 [corpo] art. 15 n.º 1 (vigor 2026-05-06). Every offence a)–n) is a "contraordenação
ambiental leve" under Lei 50/2006. -/
def Offence.grav : Offence → Grav := fun _ => .leve

/-- Source: DL 96/2013 [corpo] art. 15 n.º 5 (vigor 2026-05-06). Offences on ICNF decisions of arts. 12-A
(m), 13 (d) and 14 (e, f). -/
def Offence.onIcnfDecision : Offence → Bool
  | .d | .e | .f | .m => true
  | _ => false

structure Aggr where
  attempt : Bool
  over180 : Bool   -- n.º 5: 180 days elapsed since the deadline of the ICNF decision was missed
  recid : Bool     -- n.º 6
  deriving DecidableEq, Repr

/-- Source: DL 96/2013 [corpo] art. 15 n.º 6 (vigor 2026-05-06). Reincidência "desde que não tenham decorrido
cinco anos entre as decisões condenatórias". -/
def recid6 (prevDecision newDecision : Date) : Bool :=
  decide (newDecision ≤ addMonths prevDecision 60)

/-- On the day that makes five years they have not yet passed. -/
example : recid6 ⟨2021, 3, 10⟩ ⟨2026, 3, 10⟩ = true ∧
    recid6 ⟨2021, 3, 10⟩ ⟨2026, 3, 11⟩ = false := by decide

/-- Source: DL 96/2013 [corpo] art. 15 n.ºs 1, 3, 5, 6 (vigor 2026-05-06). Leve frame of Lei 50/2006
art. 22 n.º 2 (cents); attempt halves both limits; n.ºs 5 and 6 each double the minimum. `none`:
there is no attempt with negligence. -/
def frame15 (o : Offence) (w : Who) (cu : Cul) (ag : Aggr) : Option Frame :=
  let f := t15 o.grav w cu
  let lo := f.lo * (if ag.over180 && o.onIcnfDecision then 2 else 1) * (if ag.recid then 2 else 1)
  if ag.attempt && cu == .neg then none
  else some ⟨if ag.attempt then lo / 2 else lo, if ag.attempt then f.hi / 2 else f.hi⟩

/-- Even with every aggravation the minimum stays ≤ ⅔ of the maximum; tight for coletiva/dolo with
both doublings (24 000 € vs 36 000 €). -/
theorem frame15_ratio (o : Offence) (w : Who) (cu : Cul) (ag : Aggr) :
    ∀ f ∈ frame15 o w cu ag, 3 * f.lo ≤ 2 * f.hi := by
  obtain ⟨a, b, r⟩ := ag
  cases o <;> cases w <;> cases cu <;> cases a <;> cases b <;> cases r <;> decide

theorem frame15_nonempty (o : Offence) (w : Who) (cu : Cul) (ag : Aggr) :
    ∀ f ∈ frame15 o w cu ag, f.lo ≤ f.hi := by
  intro f hf
  have := frame15_ratio o w cu ag f hf
  omega

theorem frame15_ratio_tight :
    frame15 .m .col .dolo ⟨false, true, true⟩ = some ⟨2400000, 3600000⟩ := by decide

/-- An attempt with negligence has no coima; with dolo both limits are halved. -/
example : frame15 .a .sing .neg ⟨true, false, false⟩ = none ∧
    frame15 .a .sing .dolo ⟨true, false, false⟩ = some ⟨20000, 200000⟩ := by decide

/-- Lei 50/2006 art. 26 (reincidência only between graves/muito graves) never applies to these offences. -/
theorem ambiente_recid_never_leve (p : Grav × Cul) (o : Offence) (cu : Cul) :
    recid15 p (o.grav, cu) = false := by
  cases p.1 <;> simp [recid15, Offence.grav]

inductive Art | a3A | a4 | a5 | a12A | a13 | a14
  deriving DecidableEq, Repr

inductive CommDuty | a3A_8 | a4_4 | a5_5 | a12A_4 | a13_7 | a14_7
  deriving DecidableEq, Repr

/-- Source: DL 96/2013 [corpo] art. 13 n.ºs 6–7 (vigor 2019-01-22). Location of each communication duty of the
act (art. 3-A n.º 8, 4 n.º 4, 5 n.º 5, 12-A n.º 4, 13 n.º 7, 14 n.º 7); art. 13 n.º 6 is the execução fiscal rule. -/
def CommDuty.loc : CommDuty → Art × Nat
  | .a3A_8 => (.a3A, 8) | .a4_4 => (.a4, 4) | .a5_5 => (.a5, 5)
  | .a12A_4 => (.a12A, 4) | .a13_7 => (.a13, 7) | .a14_7 => (.a14, 7)

/-- Source: DL 96/2013 [corpo] art. 15 n.º 1 g), m) (vigor 2026-05-06). g) cites "n.º 8 do artigo 3.º-A, … n.º 4
do artigo 4.º, … n.º 5 do artigo 5.º, … n.º 6 do artigo 13.º e … n.º 7 do artigo 14.º"; m) covers all of art.
12-A. -/
def commSanctioned (d : CommDuty) : Bool :=
  [(Art.a3A, 8), (.a4, 4), (.a5, 5), (.a13, 6), (.a14, 7)].contains d.loc || d.loc.1 == .a12A

/-- Counting only the numbers that g) and m) cite, the one communication duty left out is art. 13
n.º 7. The words of g) describe that conduct too, so this alone does not show a duty without
offence. -/
theorem comm_unsanctioned_iff (d : CommDuty) : commSanctioned d = false ↔ d = .a13_7 := by
  cases d <;> decide

/-- FINDING: no communication duty is in art. 13 n.º 6, the number that g) cites. -/
theorem g_cites_no_duty (d : CommDuty) : d.loc ≠ (.a13, 6) := by
  cases d <;> decide

/-! ## Articles 17, 18, 23 -/

/-- Source: DL 96/2013 [corpo] art. 17 n.º 3 (vigor 1900-01-01). "Os autos de notícia são remetidos no prazo
máximo de cinco dias ao ICNF". -/
def autoTimely (issuedDay sentDay : Nat) : Bool :=
  decide (issuedDay ≤ sentDay ∧ sentDay ≤ fimCorrido issuedDay 5)

/-- Auto of 3 March 2026: the fifth day is a Sunday, so it may go on Monday the 9th. -/
example : [9, 10].map (fun d => autoTimely (Date.toDays ⟨2026, 3, 3⟩) (Date.toDays ⟨2026, 3, d⟩)) =
    [true, false] := by decide +kernel

/-- Source: DL 96/2013 [corpo] art. 18 (vigor 2020-12-28). Split of the coima (cents, truncated): 10 % entidade
autuante, 20 % município, 10 % ICNF, 25 % Fundo Florestal Permanente, 35 % Estado. -/
def shares (p : Nat) : List Nat := [p * 10 / 100, p * 20 / 100, p * 10 / 100, p * 25 / 100, p * 35 / 100]

theorem shares_rounding (p : Nat) : (shares p).sum ≤ p ∧ p ≤ (shares p).sum + 4 := by
  simp [shares]; omega

theorem shares_loss_4 : (shares 99).sum + 4 = 99 := by decide

/-- Source: DL 96/2013 [corpo] art. 23 (vigor 1900-01-01). Entry into force "90 dias após a sua publicação"
(published 2013-07-19, DB header). -/
def entryIntoForce : Date := Date.addDays ⟨2013, 7, 19⟩ 90

theorem entry_date : entryIntoForce = ⟨2013, 10, 17⟩ := by decide

end Law.Acts.DL_96_2013.P007
