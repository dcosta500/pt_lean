import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Ambiente
import Law.Majorias.Votes

/-!
# DL 127/2005 (zonas de intervenção florestal, ZIF), batch 007

All text read from `data/dre.sqlite3`, `DL 127/2005 [corpo]`.

## Articles formalized
* art. 3 (definitions): the quantitative parts — l) "núcleo fundador" (holdings "constituídos
  maioritariamente por espaços florestais, com pelo menos 5 % da área proposta") and q) ZIF
  ("constituída maioritariamente por espaços florestais", one single managing entity).
* art. 5: n.º 3 (State private forest only with despacho), n.º 4 a) (500–20 000 ha, ≥ 25 aderentes,
  ≥ 50 prédios), b) (continuity, with the n.º 3 enclave exception), e)/f) as judgment flags,
  n.ºs 5 and 7 (at least one of the alternative specific criteria; the 250 m width of n.º 5 b) ii)),
  n.º 6 (area above 20 000 ha with ICNF authorisation), n.º 8 (overlaps go to the ZIF with the larger
  adhering area).
* art. 7 (consulta prévia: 15-day notice, map, meeting in the area, ICNF representative).
* art. 8 (consulta pública: 30 days to publish, 20 days of publication, n.º 5 three-year extension
  for the cadastro / inventário when there is no cadastro geométrico).
* art. 9 (audiência final: within six months, 10-day notice, second consultation by simple majority
  or at the núcleo's initiative).
* art. 10 (requerimento: three years from the first consulta prévia, extendable; signatories with at
  least half of the forest spaces; 20 days to cure; tacit approval 30 days after the last elements).
* art. 12 (alteration at most once a year with ICNF authorisation; consultation needed only for an
  enlargement reaching non-aderentes; extinction on request of > 50 % of aderentes or ex officio).
* art. 15 n.ºs 2, 4, 5 (annual documents, 20-day convocation, filing deadlines).
* art. 16 (substitution of the managing entity: > 50 % of aderentes *and* > half of the forest
  spaces of the ZIF area; 15 days to notify the ICNF).
* art. 17 n.º 1 (internal regulation by "maioria relativa" of the present aderentes).
* art. 18 n.º 1 (common fund within one year), art. 19 n.º 2 (PGF within three years).
* art. 23 n.ºs 2–8 (PGF approval: 20 days of consultation, 40 days for the ICNF, suspension during
  the ≤ 20-day opinions, tacit favourable opinion, tacit approval).
* art. 28 (all listed offences are *leve* environmental offences; tentativa: limits halved), reusing
  `Law.Coimas.Ambiente.t15`.
* art. 30 (destination of the coimas: 10 / 30 / 60 %).

## Modelling choices
* Day periods are counted in calendar days on `Date.toDays` numbers ("antecedência mínima de n dias":
  meeting day − publication day ≥ n). Whether CPA art. 87 suspension applies is not decided here.
* Month / year periods use `Law.Prazos.addMonths` (CC art. 279 c)).
* Areas are in ares (1 ha = 100 a). Percentages are compared by cross-multiplication (exact).
* Art. 23 n.º 6: a single (or simultaneous) request for opinions; the suspension is the time the
  opinion takes, capped at 20 days (n.º 7: after 20 days it is deemed favourable).
* Art. 17 "maioria relativa" = more votes for than against (`Votes.plurality`), with no quorum.

## FINDINGS
* `split30_vs_split73`: depends on the reading. Art. 30 (wording in force since 2009-01-15) gives
  «10% para a entidade que dá notícia da infracção», «30 % para a AFN» and «60% para o Estado». Art.
  28 n.º 1 (since 2026-05-06) makes each offence a «contraordenação ambiental leve, punível nos
  termos da Lei-Quadro das Contraordenações Ambientais», whose art. 73 n.º 1 splits 45 / 30 / 15 /
  10 % the coimas of the «processos de contra-ordenação tramitados ao abrigo do presente regime»
  (Lei 50/2006).
  - art. 28 subjects the proceedings to Lei 50/2006, and so to its art. 73: the two splits cannot
    both govern. The State's share is 60 % under one and 10 % under the other for every coima of at
    least 2 cents, and art. 30 gives nothing to the Fundo de Intervenção Ambiental;
  - art. 30 remains as the special rule on the destination of these coimas, and art. 73 does not
    apply. No defect. It still names the «AFN», while the rest of the batch text names the ICNF,
    I. P.

## Other theorems (not findings)
* `nucleo_min_area`: with the 500 ha minimum, a núcleo fundador holds at least 25 ha.
* `area_cap_only_with_auth`, `area_floor_absolute`: n.º 6 lifts only the ceiling.
* `overlap_tie_undetermined`: art. 5 n.º 8 gives no answer when the adhering areas are equal
  (harmless in practice; a note, not a finding).
* `schedule_fits_three_years`: the longest schedule the maxima of arts. 8–9 allow (including the
  second consultation of art. 9 n.º 3) takes at most 468 days, well inside the three years of art. 10
  n.º 1 (given that six months span at most 184 days, `Law.Prazos.six_months_span`).
* `substitution_implies_extinction`, `extinction_without_substitution`: replacing the managing entity
  (art. 16) is strictly harder than extinguishing the ZIF on request (art. 12 n.º 5).
* `regulation_one_vote`: art. 17 can be satisfied by a single vote.
* `pgf_tacit_bounds`: tacit approval of the PGF comes between 40 and 60 days after submission.
* `tentativa_overlaps`: a tentativa can be fined more than a consummated offence (overlapping frames).

## Notes (not findings)
* Art. 28 n.º 1 c) prints "artigo 17:º" (typo for 17.º). Art. 28 n.º 1 a), f) refer to arts. 13 and
  24, outside this batch; only the classification is formalized.
* Art. 3 c) opens with an unbalanced quote ("'«Baldios»"); DB/typesetting artefact.
* Art. 12 n.º 6 only refers to art. 22 (not formalized here). Art. 19 n.ºs 3–5 and art. 23 n.º 1 are
  references to the forest-planning regime.

## Left out
Art. 3 definitions without a number; art. 5 n.ºs 1, 4 e)–f) and 5 contents (judgment flags only);
art. 15 n.º 1 (list of duties, judgment); art. 17 n.º 2, art. 18 n.º 2 (content).
-/

namespace Law.Acts.DL_127_2005.P007

open Law Law.Prazos

/-! ## Art. 3 — núcleo fundador and ZIF (quantitative parts) -/

/-- Source: DL 127/2005 [corpo] art. 3 l) (vigor 2017-06-13). Núcleo fundador: holdings "constituídos
maioritariamente por espaços florestais, com pelo menos 5 % da área proposta para a ZIF" (areas in ares). -/
def isNucleoFundador (holding forestInHolding proposed : Nat) : Prop :=
  2 * forestInHolding > holding ∧ 20 * holding ≥ proposed

/-- Source: DL 127/2005 [corpo] art. 3 q) (vigor 2017-06-13). ZIF: contiguous area "constituída
maioritariamente por espaços florestais", under a PGF, consistent with the PMDFCI, "administrada por uma
única entidade". -/
def isZIFArea (area forest : Nat) (contiguous hasPGF pmdfciOk : Bool) (managers : Nat) : Prop :=
  contiguous = true ∧ 2 * forest > area ∧ hasPGF = true ∧ pmdfciOk = true ∧ managers = 1

/-! ## Art. 5 — delimitation criteria -/

/-- Source: DL 127/2005 [corpo] art. 5 n.º 4 a) (vigor 2017-06-13): "área territorial mínima de 500
hectares e máxima de 20 000 hectares" (in ares). -/
def minArea : Nat := 50000
def maxArea : Nat := 2000000

/-- Source: DL 127/2005 [corpo] art. 5 n.º 4 a) (vigor 2017-06-13): "pelo menos, 25 proprietários ou
produtores florestais aderentes e 50 prédios rústicos". -/
def minAderentes : Nat := 25
def minPredios : Nat := 50

/-- Source: DL 127/2005 [corpo] art. 5 n.º 5 b) ii) (vigor 2017-06-13): other fuel-break strips "com
largura superior a 250 metros" count as compartmentation network (width in metres). -/
def qualifyingStrip (widthM : Nat) : Bool := decide (250 < widthM)

structure Delim where
  area : Nat               -- ares
  aderentes : Nat
  predios : Nat
  compatible : Bool        -- n.º 1
  includesStateForest : Bool
  stateDespacho : Bool     -- n.º 3 despacho (finanças, florestas, + defesa if affected)
  continuous : Bool        -- n.º 4 b): no enclaves other than unauthorised State areas
  expandsNeighbour : Bool  -- n.º 4 e) (judgment; true when not applicable)
  respectsPredioLimits : Bool -- n.º 4 f)
  fisiografico : Bool
  compartimentacao : Bool
  social : Bool
  ambiental : Bool
  icnfLargeAuth : Bool     -- n.º 6
  deriving DecidableEq, Repr

/-- Source: DL 127/2005 [corpo] art. 5 n.ºs 1, 3, 4 a), b), e), f), 5, 6, 7 (vigor 2017-06-13).
Valid delimitation: compatibility; State private forest only with despacho; 500 ha ≤ area ≤ 20 000 ha
(above with ICNF authorisation, n.º 6); ≥ 25 aderentes and ≥ 50 prédios; continuity; at least one of the
alternative specific criteria (n.º 7: "de adoção alternativa"). -/
def delimOk (d : Delim) : Prop :=
  d.compatible = true ∧
  (d.includesStateForest = false ∨ d.stateDespacho = true) ∧
  minArea ≤ d.area ∧ (d.area ≤ maxArea ∨ d.icnfLargeAuth = true) ∧
  minAderentes ≤ d.aderentes ∧ minPredios ≤ d.predios ∧
  d.continuous = true ∧ d.expandsNeighbour = true ∧ d.respectsPredioLimits = true ∧
  (d.fisiografico || d.compartimentacao || d.social || d.ambiental) = true

/-- Source: DL 127/2005 [corpo] art. 5 n.º 8 (vigor 2017-06-13): the overlapping area "fica afeta à ZIF
que apresentar nela maior área aderente". Returns the index of the winning proposal; `none` on a tie. -/
def overlapWinner (adhA adhB : Nat) : Option Bool :=
  if adhA > adhB then some true else if adhB > adhA then some false else none

theorem nucleo_min_area (d : Delim) (h : delimOk d) (holding forest : Nat)
    (hn : isNucleoFundador holding forest d.area) : 2500 ≤ holding := by
  obtain ⟨_, _, ha, _⟩ := h
  obtain ⟨_, h2⟩ := hn
  unfold minArea at ha; omega

theorem area_cap_only_with_auth (d : Delim) (h : delimOk d) (hbig : maxArea < d.area) :
    d.icnfLargeAuth = true := by
  obtain ⟨_, _, _, h4, _⟩ := h
  rcases h4 with h4 | h4
  · omega
  · exact h4

theorem area_floor_absolute (d : Delim) (h : d.area < minArea) : ¬ delimOk d := by
  intro ⟨_, _, ha, _⟩; omega

theorem overlap_tie_undetermined (a : Nat) : overlapWinner a a = none := by
  simp [overlapWinner]

/-! ## Arts. 7–10 — constitution procedure (day numbers) -/

/-- Source: DL 127/2005 [corpo] art. 7 n.ºs 1–5 (vigor 2014-02-19). Consulta prévia: meeting
published "com a antecedência mínima de 15 dias" by edital and on the ICNF and municipal sites, with the
1:25 000 map, held in a locality of a concelho of the area, minutes attested by the ICNF representative. -/
def consultaPreviaOk (pubDay meetingDay : Nat) (editalAndSites mapIncluded inArea icnfPresent : Bool) : Prop :=
  pubDay + 15 ≤ meetingDay ∧ editalAndSites = true ∧ mapIncluded = true ∧ inArea = true ∧ icnfPresent = true

/-- Source: DL 127/2005 [corpo] art. 8 n.ºs 1–2 (vigor 2014-02-19): elements published "no prazo máximo
de 30 dias" after the consulta prévia, and "publicitados durante 20 dias". -/
def consultaPublicaOk (prevDay pubStart pubEnd : Nat) : Prop :=
  prevDay ≤ pubStart ∧ pubStart ≤ prevDay + 30 ∧ pubEnd = pubStart + 20

/-- Source: DL 127/2005 [corpo] art. 8 n.º 5 (vigor 2014-02-19): with no cadastro geométrico, the
deadline for the n.º 1 d) elements may be extended, at the núcleo's initiative and with ICNF
authorisation, "por um prazo máximo de até três anos após a criação da ZIF". -/
def cadastroDeadlineOk (noCadastro initiative icnfAuth : Bool) (creation delivered : Date) : Prop :=
  noCadastro = true ∧ initiative = true ∧ icnfAuth = true ∧ delivered ≤ addMonths creation 36

/-- Source: DL 127/2005 [corpo] art. 9 n.ºs 1, 4, 5 (vigor 2014-02-19): audiência final "no prazo
máximo de seis meses" after the end of the last consulta pública, published "com a antecedência mínima
de 10 dias", in the area, with the ICNF representative. -/
def audienciaOk (consultEnd : Date) (pubDay meetingDay : Nat) (meeting : Date) (inArea icnfPresent : Bool) : Prop :=
  consultEnd ≤ meeting ∧ meeting ≤ addMonths consultEnd 6 ∧ meeting.toDays = meetingDay ∧
  pubDay + 10 ≤ meetingDay ∧ inArea = true ∧ icnfPresent = true

/-- Source: DL 127/2005 [corpo] art. 9 n.º 3 (vigor 2014-02-19): a second consulta pública if the
participants approve it "por maioria simples" or if the núcleo fundador so decides. -/
def secondConsultation (votesFor votesAgainst : Nat) (nucleoDecides : Bool) : Prop :=
  Majorias.Votes.plurality votesFor votesAgainst ∨ nucleoDecides = true

/-- The longest schedule from the first consulta prévia (day `p`) to the last audiência allowed by the
maxima of arts. 8 n.ºs 1–2 and 9 n.º 1, with one second consultation, given six months ≤ 184 days. -/
theorem schedule_fits_three_years (p s1 e1 a1 s2 e2 a2 : Nat)
    (h1 : consultaPublicaOk p s1 e1) (ha1 : a1 ≤ e1 + 184)
    (h2 : consultaPublicaOk a1 s2 e2) (ha2 : a2 ≤ e2 + 184) :
    a2 ≤ p + 468 := by
  unfold consultaPublicaOk at h1 h2; omega

/-- Source: DL 127/2005 [corpo] art. 10 n.ºs 1–2 (vigor 2017-06-13): requerimento filed "no prazo
máximo de três anos, a contar da realização da primeira consulta prévia, sob pena de rejeição liminar",
unless extended by the ICNF on a reasoned request (`extendedTo`). -/
def filedInTime (firstPrev filing : Date) (extendedTo : Option Date) : Prop :=
  filing ≤ addMonths firstPrev 36 ∨ (∃ e, extendedTo = some e ∧ filing ≤ e)

/-- Source: DL 127/2005 [corpo] art. 10 n.º 3 (vigor 2017-06-13): signatories representing "pelo menos,
metade dos espaços florestais existentes na área proposta" (ares). -/
def signatoriesOk (signedForest totalForest : Nat) : Prop := 2 * signedForest ≥ totalForest

/-- Source: DL 127/2005 [corpo] art. 10 n.ºs 7–8 (vigor 2017-06-13): 20 days to cure deficiencies; the
decision within 30 days "a contar da receção dos últimos elementos", after which the request "se considera
tacitamente deferido". -/
def cureDeadline (notifDay : Nat) : Nat := notifDay + 20
def tacitDeferral (lastElemDay : Nat) (decisionDay : Option Nat) : Prop :=
  match decisionDay with
  | none => True
  | some d => lastElemDay + 30 < d

/-! ## Art. 12 — alteration and extinction -/

/-- Source: DL 127/2005 [corpo] art. 12 n.º 1 (vigor 2017-06-13): alteration "com periodicidade nunca
inferior a um ano, mediante autorização do conselho diretivo do ICNF". -/
def alterationOk (lastAlteration : Option Date) (now : Date) (icnfAuth : Bool) : Prop :=
  icnfAuth = true ∧ ∀ l, lastAlteration = some l → addMonths l 12 ≤ now

/-- Source: DL 127/2005 [corpo] art. 12 n.ºs 3–4 (vigor 2017-06-13): an enlargement needs consulta
pública and audiência final unless it "não abranja terrenos de proprietários ou produtores florestais não
aderentes". -/
def enlargementNeedsConsultation (increase reachesNonAderentes : Bool) : Bool :=
  increase && reachesNonAderentes

/-- Source: DL 127/2005 [corpo] art. 12 n.º 5 (vigor 2017-06-13): extinction on request of owners
representing "mais de 50 % do universo dos aderentes". -/
def extinctionRequestOk (requesters aderentes : Nat) : Prop := 2 * requesters > aderentes

/-- Source: DL 127/2005 [corpo] art. 12 n.º 7 (vigor 2017-06-13): ex officio extinction (after
audiência prévia) for "incumprimento grave e reiterado" of the PGF, or loss of the fundamental
requirements — unless they concern the delimitation or area and the n.º 2 alteration conditions are met. -/
def exOfficioExtinction (hearing gravePGFBreach lostReq lostIsDelim alterationPossible : Bool) : Bool :=
  hearing && (gravePGFBreach || (lostReq && !(lostIsDelim && alterationPossible)))

/-! ## Arts. 15–19 — managing entity, regulation, fund, PGF -/

/-- Source: DL 127/2005 [corpo] art. 15 n.º 4 (vigor 2017-06-13): general assemblies "convocadas com
uma antecedência mínima de 20 dias". -/
def assemblyConvOk (convDay meetingDay : Nat) : Prop := convDay + 20 ≤ meetingDay

/-- Source: DL 127/2005 [corpo] art. 15 n.ºs 2, 5 (vigor 2017-06-13): report of accounts and list of
aderentes for year `y` sent to the ICNF "até ao fim do 1.º semestre do ano seguinte"; the plano anual de
atividades for year `y` "até 31 de dezembro do ano anterior". -/
def reportDue (y : Nat) : Date := ⟨y + 1, 6, 30⟩
def planDue (y : Nat) : Date := ⟨y - 1, 12, 31⟩

/-- Source: DL 127/2005 [corpo] art. 16 n.ºs 1–2 (vigor 2014-02-19): substitution of the managing entity
on the initiative of owners representing "mais de 50% do universo dos … aderentes" and holding "mais de
metade dos espaços florestais existentes na área delimitada para a ZIF"; ICNF notified within 15 days. -/
def substitutionOk (initiators aderentes initForest zifForest : Nat) : Prop :=
  2 * initiators > aderentes ∧ 2 * initForest > zifForest
def substitutionNotice (assemblyDay : Nat) : Nat := assemblyDay + 15

/-- Source: DL 127/2005 [corpo] art. 17 n.º 1 (vigor 2014-02-19): internal regulation "aprovado pela
maioria relativa dos aderentes presentes". -/
def regulationApproved (forVotes against : Nat) : Prop := Majorias.Votes.plurality forVotes against

/-- Source: DL 127/2005 [corpo] art. 18 n.º 1 (vigor 2017-06-13): common fund "no prazo máximo de um
ano após a criação da ZIF". -/
def fundDue (creation : Date) : Date := addMonths creation 12

/-- Source: DL 127/2005 [corpo] art. 19 n.º 2 (vigor 2017-06-13): PGF submitted "no prazo de três anos a
contar da data da criação da ZIF". -/
def pgfDue (creation : Date) : Date := addMonths creation 36

theorem substitution_implies_extinction (i a f z : Nat) (h : substitutionOk i a f z) :
    extinctionRequestOk i a := h.1

theorem extinction_without_substitution :
    extinctionRequestOk 26 50 ∧ ¬ substitutionOk 26 50 400 1000 := by
  unfold extinctionRequestOk substitutionOk; omega

theorem regulation_one_vote : regulationApproved 1 0 := by
  unfold regulationApproved Majorias.Votes.plurality; omega

/-! ## Art. 23 — PGF approval -/

/-- Source: DL 127/2005 [corpo] art. 23 n.ºs 2–4 (vigor 2017-06-13): the plan may be consulted "nos 20
dias subsequentes" to the presentation meeting; suggestions in writing within that period. -/
def suggestionsInTime (meetingDay suggestionDay : Nat) : Prop :=
  meetingDay ≤ suggestionDay ∧ suggestionDay ≤ meetingDay + 20

/-- Source: DL 127/2005 [corpo] art. 23 n.ºs 5–8 (vigor 2017-06-13): the ICNF has "um prazo de 40 dias";
opinions within 20 days suspend it; an opinion not given in 20 days is favourable; with no communication
by the end of the period "o plano considera-se aprovado". `opinionDays = none`: no opinion requested. -/
def pgfDeadline (receipt : Nat) (opinionDays : Option Nat) : Nat :=
  receipt + 40 + (match opinionDays with | none => 0 | some k => min k 20)

def opinionFavourable (opinionDays : Nat) (explicitFavourable : Bool) : Bool :=
  decide (20 < opinionDays) || explicitFavourable

def pgfTacitlyApproved (receipt : Nat) (opinionDays : Option Nat) (communicationDay : Option Nat) : Prop :=
  match communicationDay with
  | none => True
  | some c => pgfDeadline receipt opinionDays < c

theorem pgf_tacit_bounds (r : Nat) (o : Option Nat) :
    r + 40 ≤ pgfDeadline r o ∧ pgfDeadline r o ≤ r + 60 := by
  unfold pgfDeadline; cases o <;> simp <;> omega

/-! ## Art. 28 — contraordenações -/

/-- Source: DL 127/2005 [corpo] art. 28 n.º 1 (vigor 2026-05-06): breaches of art. 13 n.ºs 2–3; art. 15
n.º 1 c), d), f), n), n.ºs 2 and 5; art. 17 n.º 1; art. 18 n.º 1; art. 19 n.º 2; art. 24 n.ºs 1–2 —
all "contraordenação ambiental leve", punished under Lei 50/2006. -/
inductive Offence
  | a13n2 | a13n3 | a15c | a15d | a15f | a15n | a15n2 | a15n5 | a17n1 | a18n1 | a19n2 | a24n1 | a24n2
  deriving DecidableEq, Repr

def offenceClass (_ : Offence) : Coimas.Ambiente.Grav := .leve

/-- Source: DL 127/2005 [corpo] art. 28 n.ºs 1–3 (vigor 2026-05-06): the leve frame of Lei 50/2006
(`Ambiente.t15`, cents); "a tentativa é punível, sendo os limites … reduzidos para metade". -/
def frame (o : Offence) (w : Coimas.Ambiente.Who) (c : Coimas.Ambiente.Cul) (attempt : Bool) :
    Coimas.Ambiente.Frame :=
  let f := Coimas.Ambiente.t15 (offenceClass o) w c
  if attempt then ⟨f.lo / 2, f.hi / 2⟩ else f

theorem tentativa_exact_half (o : Offence) (w : Coimas.Ambiente.Who) (c : Coimas.Ambiente.Cul) :
    2 * (frame o w c true).lo = (frame o w c false).lo ∧
    2 * (frame o w c true).hi = (frame o w c false).hi := by
  cases o <;> cases w <;> cases c <;> decide

theorem tentativa_overlaps (o : Offence) (w : Coimas.Ambiente.Who) (c : Coimas.Ambiente.Cul) :
    (frame o w c false).lo < (frame o w c true).hi := by
  cases o <;> cases w <;> cases c <;> decide

/-! ## Art. 30 — destination of the coimas -/

/-- Source: DL 127/2005 [corpo] art. 30 (vigor 2009-01-15): "10% para a entidade que dá notícia da
infracção; 30 % para a AFN; 60% para o Estado" (shares of a coima `p` in cents, truncated). -/
def split30 (p : Nat) : List Nat := [p * 10 / 100, p * 30 / 100, p * 60 / 100]

theorem split30_complete (p : Nat) : (split30 p).sum ≤ p ∧ p ≤ (split30 p).sum + 2 := by
  simp only [split30, List.sum_cons, List.sum_nil]; omega

/-- Finding that depends on the reading: if the referral of art. 28 to Lei 50/2006 brings its
art. 73 n.º 1 (`Ambiente.split73`), that split and art. 30 give the State different shares (10 % and
60 %) of every coima of at least 2 cents. No defect if art. 30 remains as the special rule. -/
theorem split30_vs_split73 (p : Nat) (hp : 2 ≤ p) :
    (split30 p)[2]! ≠ (Coimas.Ambiente.split73 p)[3]! := by
  simp only [split30, Coimas.Ambiente.split73]
  simp
  omega

end Law.Acts.DL_127_2005.P007
