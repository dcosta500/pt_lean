import Law.Prazos.Auxiliares

/-!
# Regime jurídico da caça (DL 202/2004), batch 001

## Articles formalized
2 (the definitions that carry a number or a decidable condition: aglomerado, enclave, época venatória, matilha, lua
cheia, reforço cinegético, terrenos murados), 4 (prohibitions to protect fauna, authorised captures), 12 (public
land, public tender), 13 and 62 (removal of signs), 16, 38 (processes, opinion of the ICN within 30 days),
19 (obligations of managing entities, PAE), 21, 48 (renewals), 24, 33, 59 (durations), 26 (ZCM), 29 (follow-up of
ZCM, PAE approval, suspensions), 30, 34 (ZCA and ZCT), 36 (agreements), 42 (obligations of holders), 45 (change of
concessionaire), 52, 53 (non-hunting land, protection areas), 66 (hunting licence), 68 (examination jury).

## Modelling choices and readings
* Dates are `Law.Date`; periods in months are `addMonths`, or `mesesAntes` when counted back from
  a date (`Law.Prazos`). "Entre um ano e seis meses antes do termo" is inclusive at both ends.
* The diploma has no counting rule and says neither «úteis» nor «seguidos». The periods of the
  administrative procedure (opinions of the ICN of arts. 16, 29 and 38, approval of the PAE and its
  sending to the ICN, appeal of art. 68 n.º 4) are in working days (CPA, art. 87 c)). The other
  reading counts consecutive days.
* The periods to remove signs or to communicate (arts. 13, 62, 42 n.º 3, 45 n.º 3) are in
  consecutive days, and the end of these and of the fixed dates of arts. 19 f) and i) and 42 n.º 1
  e) and n.º 2 passes from a Sunday or holiday to the next working day (CC, art. 279 e)). Other
  readings: these ends pass also from a Saturday (CPA, art. 87 f)), and the periods count working
  days.
* Art. 42 n.º 4: the new POEC is a step of a procedure, so the six months pass also from a
  Saturday (CPA, art. 87 f)). The text fixes only the end, so a plan filed before the period ends
  is in time; the other reading asks for a plan filed after it. «Seguintes ao do termo» could also
  mean the six months after the month of the end, which is not encoded.
* Advance notices (arts. 19 g), 36 n.º 4, 48 n.º 2), durations and the renewal windows of arts.
  21 and 48 n.ºs 4 and 5 do not pass from a Sunday or holiday: the windows are counted back from
  the end of the concession, which is also their last limit. The other reading passes their limits.
* "Findo o prazo" (arts. 16, 19 f), 29, 38): the period is over on the day after its last day.
* Art. 19 f) "considera-se aprovado": silence of the DGRF is tacit approval. A decision exists from
  its date on, and a refusal only counts if made while the period ran: a late one does not undo the
  approval. Under CPA art. 130 n.º 2, a refusal whose notice is sent on the first working day after
  the period would still be in time. Art. 29 n.º 2 says that after 15 days "o procedimento pode
  prosseguir e vir a ser decidido sem o parecer", which reads like a copy of n.º 3 and does not say
  what happens to the plan. We follow art. 19 f); the other reading (approval still needed) is not
  encoded. Not reported as a finding because art. 19 f) settles it.
* Art. 29 n.º 4 (and art. 117 n.º 4): each suspension is an input (`Suspensao`). The days from its
  first day to the eve of its end are suspended, each once. A request for clarification ends with
  the answer, and with no answer it keeps the period suspended. Sending the plan to the ICN ends
  with the opinion or, without one in time, on the day after the ICN's 15 days, «findo o qual pode
  o procedimento prosseguir» (n.º 3), counted from the day it was sent, taken as the day of
  receipt. The text does not say when this suspension ends: in the other reading, only with the
  opinion.
* The approval of the PAE needs a favourable opinion (art. 117 n.º 3, «carece de parecer favorável»)
  and may do without one only if the ICN says nothing in its period. So an unfavourable opinion
  given in that period bars the tacit approval (`parecerImpede`). A late one does not, nor one given
  when the plan was already approved. In the other reading silence approves in any case, because
  art. 19 f) has no exception and art. 29 n.º 3, later and specific to these zones, says only
  «carece de parecer do ICN», without «favorável». An express decision is taken as given
  (`paeAprovado`): whether the DGRF could approve against the opinion is not checked.
* Art. 29 n.º 4: the five days of the DGRF are encoded for sending the plan to the ICN
  (`remessaAoICNATempo`); receiving the opinion and informing the interested party are not given
  their own bound.
* Art. 53 n.º 3: the prior authorisation of the DGRF for the signs (`sinalizacaoRegular`) is not
  made a condition of the ban of n.º 2. Under the other reading unauthorised signs do not count.
* Art. 66 n.º 1 a) "mais de 16 anos": strictly after the 16th birthday. `idade16_leituras` shows the difference with
  "16 completed years" on the birthday itself.
* Art. 42 n.º 1 g): "os dois anos precedentes" is read as the two seasons that precede the last two years of the
  concession (one average for both years). The per-year reading is `limiteSedentarias42gAno`;
  `leituras_42g_diferem` gives numbers on which they differ.
* Art. 48 n.º 5: the late filing without fee is the three months after the end of the n.º 4 window;
  later, up to the end of the concession, only with the fee. The other reading asks the fee for the
  whole time after the window, the three months included.
* Art. 48 n.º 4 to 7: the five classes of `EntradaRenovacao`; a request before the 12-month window (`cedo`) is not
  covered by the text and is not treated as one that must be refused (n.º 7 speaks of requests after the periods).
* Art. 59 "por um período de 6 anos e máximo de 12 anos": read as at least 6 and at most 12 years (the word "mínimo" is missing).
* Art. 53 n.º 1 d), e), f), i), j), l), m): the place itself is protected (band 0). Time conditions for cultures (e, f) and the
  exceptions of m) are inputs.
* What the statute leaves to portaria, despacho or judgment (conditions of aparcamentos de gado, form of signs,
  maximum tax of ZCM, taxes of art. 48 n.º 5) are inputs.

## Findings
None.

## Left out
Art. 2: the definitions that are purely descriptive (b, c, d, e, f, g, h, i, j, l, o, p, q, r, t, u, v, x, aa, bb,
cc, ee, ff, gg, ii, jj). Art. 4 n.º 2 competence of the DGRF beyond the conditions encoded. Art. 12 n.º 1 and n.º 2 are
encoded as the destination of the land. Art. 16 n.º 1 and 4, art. 38 n.º 1 and 4 (competence, procedure by portaria),
art. 19 al. a), b), c), e), h) and j) (open duties, accounting, statistics), art. 24 n.º 1 and 3, art. 26 n.º 1, art.
29 n.º 1 and 6 to 7 (competences and despachos), art. 30 n.º 3 beyond the licence flag, art. 36 n.º 5 (new agreement
on a change of right-holders, no decidable condition beyond the flag), art. 42 n.º 1 a) to d), n.º 5, art. 45 n.º 1, 2
and 5 beyond the flags, art. 48 n.º 3 (no compensation) is a constant, art. 48 n.º 8, art. 62 n.º 1, art. 66 n.º 3, art.
68 n.º 5 and 6 (Açores, criteria by portaria).
-/

namespace Law.Acts.DL_202_2004.P001

open Law

open Law.Prazos (addMonths mesesAntes fimDoPrazo fimDiasUteis passaFim calendario roll uteisEntre
  dentroDeUteis)

/-! ## Helpers -/

/-- The period of `n` working days after `inicio` is over on day `dia` ("findo o prazo"). -/
def prazoUtilFindo (inicio : Date) (n : Nat) (dia : Date) : Bool :=
  decide (fimDiasUteis inicio n < dia)

/-- "Findo o prazo, pode o procedimento prosseguir sem o parecer": the procedure may be decided if
no opinion is needed, the opinion arrived, or the working days for it are over. -/
def podeDecidirSemParecer (precisaParecer parecerRecebido : Bool) (pedido : Date) (prazo : Nat)
    (hoje : Date) : Bool :=
  !precisaParecer || parecerRecebido || prazoUtilFindo pedido prazo hoje

/-! ## Art. 2 — definitions with a condition -/

/-- Source: DL 202/2004 [decreto] art. 2 al. a) (vigor 2018-04-12). "Aglomerado populacional ou povoado": buildings
at most 50 m apart (contiguous means 0 m) and 10 or more dwellings. -/
def isAglomerado (maiorDistanciaEntreEdificiosM fogos : Nat) : Bool :=
  maiorDistanciaEntreEdificiosM ≤ 50 && 10 ≤ fogos

/-- Source: DL 202/2004 [decreto] art. 2 al. m) (vigor 2018-04-12). "Enclave": land inside a hunting zone but not part
of it, or land that borders it along at least four sevenths of its perimeter. `confinante` and `perimetro` in the same unit. -/
def isEnclave (interiorDaZona incluidoNaZona : Bool) (confinante perimetro : Nat) : Bool :=
  !incluidoNaZona && (interiorDaZona || (0 < perimetro && 4 * perimetro ≤ 7 * confinante))

/-- Source: DL 202/2004 [decreto] art. 2 al. n) (vigor 2018-04-12). "Época venatória": from 1 June of a year to 31 May of
the next. Returns the year in which the season that contains `d` began. -/
def epocaVenatoria (d : Date) : Nat := if 6 ≤ d.m then d.y else d.y - 1

/-- Source: DL 202/2004 [decreto] art. 2 al. n) (vigor 2018-04-12). `d` belongs to the season that began in `ano`. -/
def naEpoca (ano : Nat) (d : Date) : Bool := ⟨ano, 6, 1⟩ ≤ d && d ≤ ⟨ano + 1, 5, 31⟩

/-- Source: DL 202/2004 [decreto] art. 2 al. s) (vigor 2018-04-12). "Matilha de caça maior": 20 to 25 dogs. -/
def isMatilhaCacaMaior (caes : Nat) : Bool := 20 ≤ caes && caes ≤ 25

/-- Source: DL 202/2004 [decreto] art. 2 al. z) (vigor 2018-04-12). "Período de lua cheia": from the eighth night before
the night of the full moon to the night after it. Nights are day numbers (`noite + 8 ≥ cheia` avoids subtraction). -/
def noitePeriodoLuaCheia (cheia noite : Nat) : Bool := cheia ≤ noite + 8 && noite ≤ cheia + 1

/-- Source: DL 202/2004 [decreto] art. 2 al. dd) (vigor 2018-04-12). "Reforço cinegético": captured on the day of the
release or in the three following days, and only inside the hunting periods of the species. -/
def reforcoCinegeticoValido (libertacao captura : Nat) (dentroDoPeriodoVenatorio : Bool) : Bool :=
  libertacao ≤ captura && captura ≤ libertacao + 3 && dentroDoPeriodoVenatorio

/-- Source: DL 202/2004 [decreto] art. 2 al. hh) (vigor 2018-04-12). "Terrenos murados": surrounded along the whole
perimeter by a wall at least 1,5 m high (`alturaCm` in centimetres, `muroEmTodoOPerimetro`). -/
def isTerrenoMurado (muroEmTodoOPerimetro : Bool) (alturaMinimaCm : Nat) : Bool :=
  muroEmTodoOPerimetro && 150 ≤ alturaMinimaCm

/-- Every valid date (from year 1) belongs to the season `epocaVenatoria` says. -/
theorem epoca_correta (d : Date) (h : d.valid = true) (hy : 1 ≤ d.y) : naEpoca (epocaVenatoria d) d = true := by
  unfold naEpoca epocaVenatoria Date.valid at *
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  have hm := h.1.1.1
  have hm2 := h.1.1.2
  have hd := h.1.2
  have hd2 := h.2
  have : d.d ≤ 31 := by
    have : Date.daysInMonth d.y d.m ≤ 31 := by
      unfold Date.daysInMonth; split <;> (try split) <;> omega
    omega
  split <;> simp only [Bool.and_eq_true, decide_eq_true_eq] <;> constructor <;>
    (show Date.key _ ≤ Date.key _; unfold Date.key; dsimp only; omega)

/-- The 1st of June starts a new season; 31 May still belongs to the previous one. -/
theorem epoca_fronteira : epocaVenatoria ⟨2025, 5, 31⟩ = 2024 ∧ epocaVenatoria ⟨2025, 6, 1⟩ = 2025 := by decide

/-- The lunar period has exactly ten nights: the eight before the full moon, the night itself and the one after
(checked for full moons on nights 8, 20 and 365). -/
theorem lua_cheia_dez_noites :
    ((List.range 12).filter (noitePeriodoLuaCheia 8)).length = 10 ∧
    ((List.range 24).filter (noitePeriodoLuaCheia 20)).length = 10 ∧
    ((List.range 370).filter (noitePeriodoLuaCheia 365)).length = 10 := by decide

/-! ## Art. 4 — preservation of fauna -/

/-- Purposes for which the DGRF may authorise a capture. -/
inductive FimCaptura where
  | didactico | cientifico | estadoSanitario | repovoamento | reproducaoCativeiro
  deriving DecidableEq, Repr

/-- Source: DL 202/2004 [decreto] art. 4 n.ºs 2 e 3 (vigor 1900-01-01). A capture of specimens, eggs or young is lawful
only with a DGRF authorisation for one of the listed purposes, and within the number authorised; the means, periods and
places the authorisation sets are an input. -/
def capturaAutorizada (fim : Option FimCaptura) (dgrfAutorizou : Bool) (capturados autorizados : Nat)
    (dentroDosMeiosPeriodosLocais : Bool) : Bool :=
  fim.isSome && dgrfAutorizou && capturados ≤ autorizados && dentroDosMeiosPeriodosLocais

/-- Source: DL 202/2004 [decreto] art. 4 n.º 1 al. d) (vigor 1900-01-01). Hunting in burnt areas and on land bordering
them within 250 m (distance 0 = the burnt area itself) while the fire lasts and in the following 30 days. -/
def proibidoQueimada (distanciaAreaArdidaM : Nat) (inicioIncendio fimIncendio dia : Nat) : Bool :=
  distanciaAreaArdidaM ≤ 250 && inicioIncendio ≤ dia && dia ≤ fimIncendio + 30

/-- Source: DL 202/2004 [decreto] art. 4 n.º 1 al. e) (vigor 1900-01-01). Hunting on land covered with snow, except
big game. -/
def proibidoNeve (cobertoDeNeve cacaMaior : Bool) : Bool := cobertoDeNeve && !cacaMaior

/-- Source: DL 202/2004 [decreto] art. 4 n.º 1 al. f) (vigor 1900-01-01). Hunting on land completely surrounded by
water during floods, or within 250 m of the most advanced line of the flood, while it lasts and in the following 30 days. -/
def proibidoInundacao (completamenteCercado : Bool) (distanciaLinhaInundacaoM : Nat)
    (inicioInundacao fimInundacao dia : Nat) : Bool :=
  (completamenteCercado || distanciaLinhaInundacaoM ≤ 250) && inicioInundacao ≤ dia && dia ≤ fimInundacao + 30

/-- Source: DL 202/2004 [decreto] art. 4 n.º 1 al. b), c), d), e), f), g) (vigor 1900-01-01). Hunting is forbidden if the
species is not a game species; for a game species, outside the legal conditions or in the situations of d), e), f).
Abandoning the animals that help the hunter is forbidden whatever the species. -/
def proibidoCacar (especieCinegetica dentroCondicoesLegais queimada neve inundacao abandonaAnimais : Bool) : Bool :=
  abandonaAnimais || !especieCinegetica || !dentroCondicoesLegais || queimada || neve || inundacao

/-- Source: DL 202/2004 [decreto] art. 4 n.º 1 al. a) (vigor 1900-01-01). Capturing or destroying nests, burrows, eggs or
young of any species is forbidden unless authorised under n.ºs 2 and 3. -/
def proibidoCapturarNinhos (autorizada : Bool) : Bool := !autorizada

/-- The 250 m strip and 30 days are inclusive: the day after the 30 days is lawful again; a snow ban never covers big game. -/
theorem queimada_fim_do_prazo (inicio fim : Nat) :
    proibidoQueimada 250 inicio fim (fim + 30) = (inicio ≤ fim + 30) ∧
    proibidoQueimada 250 inicio fim (fim + 31) = false := by
  unfold proibidoQueimada
  constructor <;> simp <;> omega

theorem neve_nunca_caca_maior (n : Bool) : proibidoNeve n true = false := by simp [proibidoNeve]

/-- An authorisation never covers more specimens than the number it fixes. -/
theorem captura_nunca_excede (f d c a m) (h : capturaAutorizada f d c a m = true) : c ≤ a := by
  unfold capturaAutorizada at h; simp at h; omega

/-! ## Art. 12 — public-sector land -/

/-- Where public land may go. -/
inductive DestinoSectorPublico where
  | zcnZcm | zcaZctPorConcurso | zcaZctSemConcurso
  deriving DecidableEq, Repr

/-- Source: DL 202/2004 [decreto] art. 12 n.º 3 (vigor 1900-01-01). The tender is not required if (a) the total area
does not exceed 300 ha, (b) the managing entity proposes to exploit directly or together with another, or (c) the area
exceeds 300 ha, it is a renewal and valid exploitation agreements exist. -/
def concursoDispensado (areaTotalHa : Nat) (entidadeExploraDirecta renovacao acordosValidos : Bool) : Bool :=
  areaTotalHa ≤ 300 || entidadeExploraDirecta || (300 < areaTotalHa && renovacao && acordosValidos)

/-- Source: DL 202/2004 [decreto] art. 12 n.ºs 1 e 2 (vigor 1900-01-01). Public land goes first to ZCN and ZCM; only if
the DGRF (with the ICN in classified areas) finds that inadequate may it, by public tender (unless dispensed under n.º 3),
form or join ZCA or ZCT. -/
def destinoTerrenoSectorPublico (constituicaoZcnZcmInadequada : Bool) (areaTotalHa : Nat)
    (entidadeExploraDirecta renovacao acordosValidos : Bool) : DestinoSectorPublico :=
  if !constituicaoZcnZcmInadequada then .zcnZcm
  else if concursoDispensado areaTotalHa entidadeExploraDirecta renovacao acordosValidos then .zcaZctSemConcurso
  else .zcaZctPorConcurso

/-- Over 300 ha, a tender is needed unless the managing entity exploits directly or it is a renewal with agreements. -/
theorem concurso_acima_300 (a : Nat) (h : 300 < a) (e r v : Bool) :
    concursoDispensado a e r v = (e || (r && v)) := by
  unfold concursoDispensado
  have : ¬ a ≤ 300 := by omega
  simp [this, h]

/-- Land of up to 300 ha never needs a tender. -/
theorem concurso_ate_300 (a : Nat) (h : a ≤ 300) (e r v : Bool) : concursoDispensado a e r v = true := by
  simp [concursoDispensado, h]

/-! ## Arts. 13 and 62 — removal of signs -/

/-- Outcome of the removal of signs. -/
structure Levantamento where
  /-- The DGRF removes the signs. -/
  dgrfLevanta : Bool
  /-- The expenses are charged to the former holder. -/
  despesasDoAntigoTitular : Bool
  deriving DecidableEq, Repr

/-- The former holder has 30 days from extinction; after that, if the signs are still there, the DGRF removes them at
the holder's cost. -/
def levantamentoSinalizacao (extincao hoje : Date) (sinalizacaoRetirada : Bool) : Levantamento :=
  let falta := !sinalizacaoRetirada && decide (fimDoPrazo extincao 30 < hoje)
  ⟨falta, falta⟩

/-- Source: DL 202/2004 [decreto] art. 13 n.ºs 1 e 2 (vigor 1900-01-01). Signs of a hunting zone: the former holder
removes them within 30 days of extinction; afterwards the DGRF does, at the former holder's cost. -/
def levantamentoZonaDeCaca (extincao hoje : Date) (sinalizacaoRetirada : Bool) : Levantamento :=
  levantamentoSinalizacao extincao hoje sinalizacaoRetirada

/-- Source: DL 202/2004 [decreto] art. 62 n.ºs 2 e 3 (vigor 1900-01-01). Signs of the non-hunting right: the holders
remove them within 30 days of extinction; afterwards the DGRF does and the persons responsible pay. -/
def levantamentoDireitoNaoCaca (extincao hoje : Date) (sinalizacaoRetirada : Bool) : Levantamento :=
  levantamentoSinalizacao extincao hoje sinalizacaoRetirada

/-- Source: DL 202/2004 [decreto] art. 62 n.º 1 (vigor 1900-01-01). Holders of the non-hunting right must put up the
signs and keep them in good condition. -/
def obrigacaoSinalizacaoNaoCaca (colocada bomEstado : Bool) : Bool := colocada && bomEstado

/-- The DGRF never acts inside the 30 days, and whenever it acts the former holder pays. -/
theorem levantamento_so_apos_30 (e h : Date) (r : Bool)
    (x : (levantamentoSinalizacao e h r).dgrfLevanta = true) :
    fimDoPrazo e 30 < h ∧ r = false := by
  unfold levantamentoSinalizacao at x
  simp only [Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq] at x
  exact ⟨x.2, x.1⟩

theorem levantamento_custo (e h : Date) (r : Bool) :
    (levantamentoSinalizacao e h r).despesasDoAntigoTitular = (levantamentoSinalizacao e h r).dgrfLevanta := rfl

/-- Signs of a zone extinct on 1 May 2026: the 30th day is Sunday, 31 May, so the former holder
still has Monday, 1 June. -/
example : [1, 2].map (fun d =>
    (levantamentoZonaDeCaca ⟨2026, 5, 1⟩ ⟨2026, 6, d⟩ false).dgrfLevanta) = [false, true] := by
  decide +kernel

/-! ## Arts. 16 and 38 — processes and opinion of the ICN -/

/-- Source: DL 202/2004 [decreto] art. 16 n.ºs 2 e 3 (vigor 1900-01-01). Processes of ZCN and ZCM that include land in
classified areas need an ICN opinion; after 30 days without it the procedure may go on and be decided without it. -/
def podeDecidirCriacaoZcnZcm (terrenosEmAreasClassificadas parecerRecebido : Bool) (pedidoParecer hoje : Date) : Bool :=
  podeDecidirSemParecer terrenosEmAreasClassificadas parecerRecebido pedidoParecer 30 hoje

/-- Source: DL 202/2004 [decreto] art. 38 n.ºs 2 e 3 (vigor 1900-01-01). Processes of concession of ZCA and ZCT that
include land in classified areas need an ICN opinion; after 30 days without it the procedure may go on without it. -/
def podeDecidirConcessaoZcaZct (terrenosEmAreasClassificadas parecerRecebido : Bool) (pedidoParecer hoje : Date) : Bool :=
  podeDecidirSemParecer terrenosEmAreasClassificadas parecerRecebido pedidoParecer 30 hoje

/-- Request of Monday, 2 March 2026: the 30th working day is 14 April (Good Friday is not one). -/
theorem parecer_trinta_dias_uteis :
    podeDecidirCriacaoZcnZcm true false ⟨2026, 3, 2⟩ ⟨2026, 4, 14⟩ = false ∧
    podeDecidirCriacaoZcnZcm true false ⟨2026, 3, 2⟩ ⟨2026, 4, 15⟩ = true := by decide +kernel

/-! ## Art. 19 — obligations of managing entities -/

/-- Source: DL 202/2004 [decreto] art. 19 al. f) (vigor 2018-04-12). The PAE is delivered to the
DGRF until 15 July of each year (`ano`), or the next working day. -/
def paeEntregueATempo (ano : Nat) (entrega : Date) : Bool := entrega ≤ passaFim ⟨ano, 7, 15⟩

/-- An opinion of the ICN: the day it was given and whether it is favourable. -/
structure ParecerICN where
  data : Date
  favoravel : Bool

/-- Source: DL 202/2004 [decreto] art. 29 n.ºs 3 e 4 (vigor 2011-01-10). A suspension of the
period to approve the PAE. -/
inductive Suspensao
  /-- the plan goes to the ICN, whose period ends on `limite` (later than the 15 days if it asked
  for documents, art. 117 n.º 5) -/
  | parecerICN (envio limite : Date) (parecer : Option ParecerICN)
  /-- clarification is asked of the interested party -/
  | esclarecimentos (pedido : Date) (resposta : Option Date)

/-- The plan sent to the ICN on `envio`, which has 15 working days and asks for no documents. -/
def envioAoICN (envio : Date) (parecer : Option ParecerICN) : Suspensao :=
  .parecerICN envio (fimDiasUteis envio 15) parecer

def Suspensao.inicio : Suspensao → Date
  | .parecerICN envio _ _ => envio
  | .esclarecimentos pedido _ => pedido

/-- The first day that counts again, `none` while a request for clarification has no answer. -/
def Suspensao.recomeco : Suspensao → Option Date
  | .parecerICN _ limite parecer =>
    some (((parecer.map (·.data)).filter fun p => decide (p ≤ limite)).getD (limite.addDays 1))
  | .esclarecimentos _ resposta => resposta

/-- Day number `dia` falls in one of the suspensions. -/
def estaSuspenso (suspensoes : List Suspensao) (dia : Nat) : Bool :=
  suspensoes.any fun s =>
    decide (s.inicio.toDays ≤ dia) && s.recomeco.all fun r => decide (dia < r.toDays)

/-- A working day outside every suspension. -/
def diaContado (suspensoes : List Suspensao) (dia : Nat) : Bool :=
  calendario.biz dia && !estaSuspenso suspensoes dia

/-- Source: DL 202/2004 [decreto] art. 29 n.ºs 2 e 4 (vigor 2011-01-10). The 15 days to approve the
PAE are over on day `dia`: 15 working days outside the suspensions ended before it. -/
def prazoAprovacaoPaeFindo (entrega dia : Date) (suspensoes : List Suspensao) : Bool :=
  !dentroDeUteis (diaContado suspensoes) entrega.toDays 15 dia.toDays

/-- A decision of the DGRF on the PAE: its date and whether it approves the plan. -/
structure DecisaoPae where
  data : Date
  aprova : Bool

/-- An unfavourable opinion given in the ICN's period, before the plan was approved by silence, bars
that approval. Source: DL 202/2004 [decreto] art. 117 n.º 3 (vigor 2005-11-29). -/
def parecerImpede (entrega : Date) (suspensoes : List Suspensao) : Bool :=
  suspensoes.any fun
    | .parecerICN _ limite (some p) => !p.favoravel && decide (p.data ≤ limite) &&
        !prazoAprovacaoPaeFindo entrega p.data suspensoes
    | _ => false

/-- On day `dia` the silence of the DGRF has approved the plan.
Source: DL 202/2004 [decreto] art. 19 al. f) (vigor 2018-04-12), art. 117 n.º 3 (vigor
2005-11-29). -/
def paeTacitamenteAprovado (entrega dia : Date) (suspensoes : List Suspensao) : Bool :=
  prazoAprovacaoPaeFindo entrega dia suspensoes && !parecerImpede entrega suspensoes

/-- Source: DL 202/2004 [decreto] art. 19 al. f) (vigor 2018-04-12). The PAE is approved by the
DGRF, or «findo o qual se considera aprovado»: a decision dated after `hoje` does not count yet, and
a refusal only if the plan was not approved by silence on its date. -/
def paeAprovado (entrega hoje : Date) (suspensoes : List Suspensao)
    (decisao : Option DecisaoPae) : Bool :=
  match decisao.filter fun d => decide (d.data ≤ hoje) with
  | some d => d.aprova || paeTacitamenteAprovado entrega d.data suspensoes
  | none => paeTacitamenteAprovado entrega hoje suspensoes

/-- Source: DL 202/2004 [decreto] art. 19 al. d) (vigor 2018-04-12). The managing entity may not allow hunting until the
PAE is approved. -/
def cacaPermitidaPelaEntidade (paeEstaAprovado : Bool) : Bool := paeEstaAprovado

/-- Source: DL 202/2004 [decreto] art. 19 al. g) (vigor 2018-04-12). After approval of the PAE, the conditions of
application and access to the hunting days are published at least 10 days before the deadline for applications. -/
def divulgacaoATempo (aprovacao divulgacao limiteCandidaturas : Date) : Bool :=
  aprovacao ≤ divulgacao && divulgacao.toDays + 10 ≤ limiteCandidaturas.toDays

/-- Source: DL 202/2004 [decreto] art. 19 al. i) (vigor 2018-04-12). The results of the previous season's hunting and
financial execution go to the DGRF until 15 June of each year (`ano`), or the next working day. -/
def resultadosEntreguesATempo19 (ano : Nat) (entrega : Date) : Bool :=
  entrega ≤ passaFim ⟨ano, 6, 15⟩

/-- Days that do not count after day `m` add nothing to the count. -/
theorem uteisEntre_parado (util : Nat → Bool) (a m b : Nat) (h : ∀ t, m < t → util t = false) :
    uteisEntre util a b ≤ uteisEntre util a m := by
  induction b with
  | zero => simp [uteisEntre]
  | succ b ih =>
    by_cases hb : b + 1 ≤ m
    · unfold uteisEntre
      exact (List.range_sublist.mpr (by omega)).countP_le
    · have igual : uteisEntre util a (b + 1) = uteisEntre util a b := by
        unfold uteisEntre
        by_cases ha : a ≤ b
        · have fora : util (a + 1 + (b - a)) = false := h _ (by omega)
          rw [show b + 1 - a = (b - a) + 1 by omega, List.range_succ, List.countP_append]
          simp [fora]
        · rw [show b + 1 - a = 0 by omega, show b - a = 0 by omega]
      omega

theorem uteisEntre_mono (util : Nat → Bool) (a : Nat) {b c : Nat} (h : b ≤ c) :
    uteisEntre util a b ≤ uteisEntre util a c := by
  unfold uteisEntre
  exact (List.range_sublist.mpr (by omega)).countP_le

/-- Once the period to approve the PAE is over, it stays over. -/
theorem pae_findo_mono (entrega : Date) (suspensoes : List Suspensao) {a b : Date}
    (h : a.toDays ≤ b.toDays) (ha : prazoAprovacaoPaeFindo entrega a suspensoes = true) :
    prazoAprovacaoPaeFindo entrega b suspensoes = true := by
  simp only [prazoAprovacaoPaeFindo, dentroDeUteis, Bool.not_eq_true', decide_eq_false_iff_not,
    Nat.not_lt] at ha ⊢
  exact Nat.le_trans ha (uteisEntre_mono _ _ (by omega))

/-- A decision dated after the end of the period, approval or refusal, does not undo the tacit
approval. -/
theorem decisao_tardia_nao_desfaz (entrega fim hoje : Date) (suspensoes : List Suspensao)
    (d : DecisaoPae) (h : prazoAprovacaoPaeFindo entrega fim suspensoes = true)
    (hp : parecerImpede entrega suspensoes = false)
    (hf : fim.toDays ≤ d.data.toDays) (hd : d.data ≤ hoje) :
    paeAprovado entrega hoje suspensoes (some d) = true := by
  simp [paeAprovado, paeTacitamenteAprovado, Option.filter, hd, hp,
    pae_findo_mono entrega suspensoes hf h]

/-- A plan filed on 15 July 2026 is deemed approved only from 6 August: the 15th working day is 5
August. -/
theorem pae_tacito_exemplo :
    paeAprovado ⟨2026, 7, 15⟩ ⟨2026, 8, 5⟩ [] none = false ∧
    paeAprovado ⟨2026, 7, 15⟩ ⟨2026, 8, 6⟩ [] none = true := by decide +kernel

/-- A refusal on the last day, 5 August, holds; one of 6 August comes too late; one of 2 November
does not exist yet on 6 August. -/
example : paeAprovado ⟨2026, 7, 15⟩ ⟨2026, 8, 6⟩ [] (some ⟨⟨2026, 8, 5⟩, false⟩) = false ∧
    paeAprovado ⟨2026, 7, 15⟩ ⟨2026, 8, 6⟩ [] (some ⟨⟨2026, 8, 6⟩, false⟩) = true ∧
    paeAprovado ⟨2026, 7, 15⟩ ⟨2026, 8, 6⟩ [] (some ⟨⟨2026, 11, 2⟩, false⟩) = true := by
  decide +kernel

/-- Refused in November, the plan was already approved by silence in August. -/
example : paeAprovado ⟨2026, 7, 15⟩ ⟨2026, 12, 1⟩ [] (some ⟨⟨2026, 11, 2⟩, false⟩) = true :=
  decisao_tardia_nao_desfaz _ ⟨2026, 8, 6⟩ _ _ _ (by decide +kernel) (by decide)
    (by decide +kernel) (by decide)

/-- 15 July 2029 and 15 June 2025 are Sundays: the Monday is still in time. -/
example : [16, 17].map (fun d => paeEntregueATempo 2029 ⟨2029, 7, d⟩) = [true, false] ∧
    [16, 17].map (fun d => resultadosEntreguesATempo19 2025 ⟨2025, 6, d⟩) = [true, false] := by
  decide +kernel

/-! ## Arts. 21 and 48 — renewal of transfers and concessions -/

/-- Source: DL 202/2004 [decreto] art. 21 (vigor 1900-01-01). The request for renewal of a transfer of management is
filed between one year and six months before the end of the transfer. -/
def renovacaoTransferenciaATempo (termo requerimento : Date) : Bool :=
  mesesAntes termo 12 ≤ requerimento && requerimento ≤ mesesAntes termo 6

/-- When a renewal request reaches the services. -/
inductive EntradaRenovacao where
  | cedo | noPrazo | tardiaSemTaxa | tardiaComTaxa | fora
  deriving DecidableEq, Repr

/-- Source: DL 202/2004 [decreto] art. 48 n.ºs 4, 5 e 6 (vigor 2018-04-12). Renewal of a concession (also automatic
renewal, n.º 6): the request goes in between 12 and 6 months before the end; in the three months after that period it may
still be filed; until the end of the concession it may be filed on payment of the fees fixed by despacho. `cedo`: filed
before the 12-month window opens (the article does not deal with it); `fora`: after the end of the concession. -/
def classificaEntradaRenovacao (termo requerimento : Date) : EntradaRenovacao :=
  if requerimento < mesesAntes termo 12 then .cedo
  else if requerimento ≤ mesesAntes termo 6 then .noPrazo
  else if requerimento ≤ addMonths (mesesAntes termo 6) 3 then .tardiaSemTaxa
  else if requerimento ≤ termo then .tardiaComTaxa
  else .fora

/-- Source: DL 202/2004 [decreto] art. 48 n.º 7 (vigor 2018-04-12). Once the n.º 5 periods have passed (the request
arrives after the end of the concession), the DGRF must refuse the renewal (without prejudice to art. 39 al. a), the input
`excecaoArt39a`). -/
def renovacaoDeveSerRecusada (termo requerimento : Date) (excecaoArt39a : Bool) : Bool :=
  classificaEntradaRenovacao termo requerimento == .fora && !excecaoArt39a

/-- Source: DL 202/2004 [decreto] art. 48 n.º 1 (vigor 2018-04-12). Automatic renewal: the despacho provides for it and
the original conditions are unchanged, or, during the concession or renewal, the conditions that allow it come to be met. -/
def renovacaoAutomaticaPossivel (despachoPrevê condicoesInalteradas passaramAReunirSe : Bool) : Bool :=
  (despachoPrevê && condicoesInalteradas) || passaramAReunirSe

/-- Source: DL 202/2004 [decreto] art. 48 n.º 2 (vigor 2018-04-12). At the end of each concession the State may denounce
the automatic renewal by notifying the concessionaire at least one year before the end. -/
def denunciaDoEstadoATempo (termo notificacao : Date) : Bool := notificacao ≤ mesesAntes termo 12

/-- Source: DL 202/2004 [decreto] art. 48 n.º 3 (vigor 2018-04-12). Non-renewal gives no right to compensation. -/
def direitoAIndemnizacaoPorNaoRenovacao : Bool := false

/-- Source: DL 202/2004 [decreto] art. 48 n.º 9 (vigor 2018-04-12). If the renewal was requested within the n.º 4 and
n.º 5 periods and the process is not concluded, hunting and hunting activities are suspended from the end of the
concession until publication of the despacho, for at most six months. -/
def cacaSuspensaPorRenovacaoPendente (termo hoje : Date) (requeridaNosPrazos : Bool) (despachoPublicadoEm : Option Date) : Bool :=
  requeridaNosPrazos && termo < hoje && hoje ≤ addMonths termo 6 &&
    (match despachoPublicadoEm with | none => true | some p => hoje < p)

/-- Examples of the five classes for a concession ending on 31 December 2030. -/
theorem renovacao_exemplos :
    classificaEntradaRenovacao ⟨2030, 12, 31⟩ ⟨2030, 6, 30⟩ = .noPrazo ∧
    classificaEntradaRenovacao ⟨2030, 12, 31⟩ ⟨2030, 7, 1⟩ = .tardiaSemTaxa ∧
    classificaEntradaRenovacao ⟨2030, 12, 31⟩ ⟨2030, 9, 30⟩ = .tardiaSemTaxa ∧
    classificaEntradaRenovacao ⟨2030, 12, 31⟩ ⟨2030, 10, 1⟩ = .tardiaComTaxa ∧
    classificaEntradaRenovacao ⟨2030, 12, 31⟩ ⟨2031, 1, 1⟩ = .fora ∧
    classificaEntradaRenovacao ⟨2030, 12, 31⟩ ⟨2029, 12, 30⟩ = .cedo ∧
    classificaEntradaRenovacao ⟨2030, 12, 31⟩ ⟨2030, 12, 31⟩ = .tardiaComTaxa := by decide

/-- A request on time under art. 21 is on time under art. 48 n.º 4 (same window). -/
theorem janela_21_igual_48 (t r : Date) :
    renovacaoTransferenciaATempo t r = true ↔ classificaEntradaRenovacao t r = .noPrazo := by
  unfold renovacaoTransferenciaATempo classificaEntradaRenovacao
  by_cases h1 : r < mesesAntes t 12
  · have : ¬ mesesAntes t 12 ≤ r := fun h => by
      have h' : (mesesAntes t 12).key ≤ r.key := h
      have h'' : r.key < (mesesAntes t 12).key := h1
      omega
    simp [h1, this]
  · have h1' : mesesAntes t 12 ≤ r := by
      have h'' : ¬ r.key < (mesesAntes t 12).key := h1
      show (mesesAntes t 12).key ≤ r.key
      omega
    by_cases h2 : r ≤ mesesAntes t 6
    · simp [h1, h1', h2]
    · simp only [h1, h2, if_false]
      split <;> (try split) <;> simp

/-! ## Arts. 24, 26, 33, 34 and 59 — durations and areas -/

/-- Source: DL 202/2004 [decreto] art. 24 n.º 2 (vigor 2011-01-10). Management of a ZCN is transferred for at least 6 and
at most 12 years. -/
def duracaoTransferenciaZcnValida (anos : Nat) : Bool := 6 ≤ anos && anos ≤ 12

/-- Source: DL 202/2004 [decreto] art. 33 (vigor 2005-11-29). Concession of ZCA and ZCT: at least 6 and at most 12 years,
renewable for equal periods (the renewal has the same length as the period it renews). -/
def duracaoConcessaoValida (anos : Nat) : Bool := 6 ≤ anos && anos ≤ 12

/-- Source: DL 202/2004 [decreto] art. 33 (vigor 2005-11-29). Renewal "por iguais períodos". -/
def renovacaoConcessaoValida (anosPeriodoAnterior anosRenovacao : Nat) : Bool :=
  duracaoConcessaoValida anosPeriodoAnterior && anosRenovacao == anosPeriodoAnterior

/-- Source: DL 202/2004 [decreto] art. 59 (vigor 2005-11-29). The non-hunting right is granted for at least 6 and at most
12 years, automatically renewable for equal periods. -/
def duracaoDireitoNaoCacaValida (anos : Nat) : Bool := 6 ≤ anos && anos ≤ 12

/-- Source: DL 202/2004 [decreto] art. 59 (vigor 2005-11-29). Automatic renewal of the non-hunting right for an equal period. -/
def renovacaoDireitoNaoCacaValida (anosPeriodoAnterior anosRenovacao : Nat) : Bool :=
  duracaoDireitoNaoCacaValida anosPeriodoAnterior && anosRenovacao == anosPeriodoAnterior

/-- Source: DL 202/2004 [decreto] art. 26 n.º 2 (vigor 2011-01-10). ZCM are constituted for periods of six years. -/
def duracaoZcmValida (anos : Nat) : Bool := anos == 6

/-- Source: DL 202/2004 [decreto] art. 26 n.º 3 (vigor 2011-01-10). The fee to hunt in a ZCM cannot exceed the maximum
set by portaria (`maximoPortaria`, an input). -/
def taxaZcmValida (taxa maximoPortaria : Nat) : Bool := taxa ≤ maximoPortaria

/-- Source: DL 202/2004 [decreto] art. 26 n.º 4 (vigor 2011-01-10). Hunting is not allowed in at least one tenth of the
area of a ZCM (and that area must be identified to hunters and inspectors). -/
def reservaZcmValida (areaSemCaca areaTotal : Nat) (identificada : Bool) : Bool :=
  areaTotal ≤ 10 * areaSemCaca && identificada

/-- Source: DL 202/2004 [decreto] art. 30 n.º 1 (vigor 2011-01-10). A ZCA is conceded to associations of hunters with at
least 20 members. -/
def concessionarioZcaValido (associacaoDeCacadores : Bool) (associados : Nat) : Bool :=
  associacaoDeCacadores && 20 ≤ associados

/-- Source: DL 202/2004 [decreto] art. 30 n.º 2 (vigor 2011-01-10). A ZCT is conceded to public or private entities whose
object is the economic exploitation of game resources. -/
def concessionarioZctValido (entidadePublicaOuPrivada objetoExploracaoEconomica : Bool) : Bool :=
  entidadePublicaOuPrivada && objetoExploracaoEconomica

/-- Source: DL 202/2004 [decreto] art. 30 n.º 3 (vigor 2011-01-10). Tourist services beside the hunting in a ZCT need a
licence from the Ministry of Economy. -/
def servicosTuristicosZctPermitidos (licenciadoPeloMinisterioDaEconomia : Bool) : Bool := licenciadoPeloMinisterioDaEconomia

/-- Source: DL 202/2004 [decreto] art. 34 n.º 1 (vigor 2005-11-29). In a ZCA invited hunters cannot be charged for hunting
or hunting activities: a charge is lawful only if the person is not an invited hunter. -/
def cobrancaPermitidaZca (cacadorConvidado : Bool) : Bool := !cacadorConvidado

/-- Source: DL 202/2004 [decreto] art. 34 n.º 2 (vigor 2005-11-29). The area corresponding to each member of a ZCA cannot be
more than 50 ha: total area at most 50 ha times the number of members. -/
def areaPorAssociadoValida (areaHa associados : Nat) : Bool := areaHa ≤ 50 * associados

/-- Fewest members of a ZCA of `areaHa` hectares that satisfy art. 30 n.º 1 (20) and art. 34 n.º 2 (50 ha each). -/
def associadosMinimosZca (areaHa : Nat) : Nat := max 20 ((areaHa + 49) / 50)

/-- Both rules together: a ZCA is valid exactly when it has at least `associadosMinimosZca` members. Below 1000 ha the
20-member minimum governs; above, the 50 ha ceiling. -/
theorem zca_associados_minimos (area n : Nat) :
    (concessionarioZcaValido true n && areaPorAssociadoValida area n) = true ↔ associadosMinimosZca area ≤ n := by
  unfold concessionarioZcaValido areaPorAssociadoValida associadosMinimosZca
  simp only [Bool.true_and, Bool.and_eq_true, decide_eq_true_eq]
  omega

theorem zca_ate_1000ha (area : Nat) (h : area ≤ 1000) : associadosMinimosZca area = 20 := by
  unfold associadosMinimosZca; omega

/-- The six-year ZCM period is the minimum of the 6 to 12 year range for the other zones. -/
theorem zcm_seis_anos_no_intervalo : duracaoZcmValida 6 = true ∧ duracaoConcessaoValida 6 = true := by decide

/-! ## Art. 29 — follow-up of municipal zones -/

/-- Source: DL 202/2004 [decreto] art. 29 n.º 3 (vigor 2011-01-10). The ICN gives its opinion on the PAE of a ZCM that
includes classified areas within 15 working days (from receipt), after which the procedure may go
on without it. -/
def podeDecidirPaeZcmSemParecer (areasClassificadas parecerRecebido : Bool) (recebidoPeloICN hoje : Date) : Bool :=
  podeDecidirSemParecer areasClassificadas parecerRecebido recebidoPeloICN 15 hoje

/-- Source: DL 202/2004 [decreto] art. 29 n.º 4 (vigor 2011-01-10). The DGRF has five days to send
the plan to the ICN (working days from the day the plan is received). -/
def remessaAoICNATempo (recebidoPelaDGRF enviado : Date) : Bool :=
  enviado ≤ fimDiasUteis recebidoPelaDGRF 5

/-- Source: DL 202/2004 [decreto] art. 29 n.º 5 (vigor 2011-01-10). Hunting is forbidden until the PAE is approved. -/
def cacaPermitidaZcm (paeEstaAprovado : Bool) : Bool := paeEstaAprovado

/-- Source: DL 202/2004 [decreto] art. 29 n.º 8 (vigor 2011-01-10). If the managing entities requested the renewal in time
and the processes are not concluded by the end of the transfer, hunting is suspended until publication of the despacho,
for at most six months. -/
def cacaSuspensaZcmRenovacaoPendente (termo hoje : Date) (requeridaAtempo : Bool) (despachoPublicadoEm : Option Date) : Bool :=
  cacaSuspensaPorRenovacaoPendente termo hoje requeridaAtempo despachoPublicadoEm

/-- A request for clarification with no answer, made while the period ran, keeps it from ever
ending: the deemed approval of a PAE has no latest date. It is not so for the ICN's opinion. -/
theorem pedido_sem_resposta_suspende (entrega pedido dia : Date)
    (h : prazoAprovacaoPaeFindo entrega pedido [] = false) :
    prazoAprovacaoPaeFindo entrega dia [.esclarecimentos pedido none] = false := by
  have parado : ∀ b, uteisEntre (diaContado [.esclarecimentos pedido none]) entrega.toDays b ≤
      uteisEntre (diaContado [.esclarecimentos pedido none]) entrega.toDays
        (pedido.toDays - 1) := by
    intro b
    refine uteisEntre_parado _ _ _ _ fun t ht => ?_
    have : pedido.toDays ≤ t := by omega
    simp [diaContado, estaSuspenso, Suspensao.inicio, Suspensao.recomeco, this]
  have menos : uteisEntre (diaContado [.esclarecimentos pedido none]) entrega.toDays
      (pedido.toDays - 1) ≤
      uteisEntre (diaContado []) entrega.toDays (pedido.toDays - 1) := by
    refine List.countP_mono_left fun i _ hi => ?_
    simp only [diaContado, Bool.and_eq_true] at hi ⊢
    exact ⟨hi.1, rfl⟩
  simp only [prazoAprovacaoPaeFindo, dentroDeUteis, Bool.not_eq_false', decide_eq_true_eq] at h ⊢
  exact Nat.lt_of_le_of_lt (Nat.le_trans (parado _) menos) h

/-- A suspension that begins after the period is over changes nothing. -/
theorem pedido_tardio_nao_suspende (entrega dia : Date) (nova : Suspensao)
    (suspensoes : List Suspensao)
    (h : prazoAprovacaoPaeFindo entrega nova.inicio suspensoes = true)
    (hd : nova.inicio.toDays ≤ dia.toDays) :
    prazoAprovacaoPaeFindo entrega dia (nova :: suspensoes) = true := by
  refine pae_findo_mono entrega _ hd ?_
  simp only [prazoAprovacaoPaeFindo, dentroDeUteis, Bool.not_eq_true', decide_eq_false_iff_not,
    Nat.not_lt] at h ⊢
  refine Nat.le_trans h (List.countP_mono_left fun i hi hc => ?_)
  have antes : ¬ nova.inicio.toDays ≤ entrega.toDays + 1 + i := by
    have := List.mem_range.mp hi
    omega
  simpa [diaContado, estaSuspenso, antes] using hc

/-- Plan of 1 July 2026 sent to the ICN on 3 July, with no opinion: the ICN's period ends on 24
July, and the plan is approved from 14 August. An opinion of 27 July comes too late to change it; a
request for clarification with no answer would still stop it. -/
example : [13, 14].map (fun d =>
      paeAprovado ⟨2026, 7, 1⟩ ⟨2026, 8, d⟩ [envioAoICN ⟨2026, 7, 3⟩ none] none) =
      [false, true] ∧
    paeAprovado ⟨2026, 7, 1⟩ ⟨2026, 8, 14⟩
      [envioAoICN ⟨2026, 7, 3⟩ (some ⟨⟨2026, 7, 27⟩, false⟩)] none = true ∧
    paeAprovado ⟨2026, 7, 1⟩ ⟨2026, 9, 1⟩ [.esclarecimentos ⟨2026, 7, 3⟩ none] none = false := by
  decide +kernel

/-- The same plan with an opinion of 20 July, inside the ICN's period: silence approves it only if
the opinion is favourable. -/
example : [true, false].map (fun favoravel => paeAprovado ⟨2026, 7, 1⟩ ⟨2026, 9, 1⟩
      [envioAoICN ⟨2026, 7, 3⟩ (some ⟨⟨2026, 7, 20⟩, favoravel⟩)] none) = [true, false] := by
  decide +kernel

/-- Plan of 2 March 2026. With the plan at the ICN and clarification pending on the same days, 9 to
15 March, those days count once: the period ends on 30 March. If the clarification runs two days
longer, it ends on 1 April. -/
example : [30, 31].map (fun d => prazoAprovacaoPaeFindo ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩
      [envioAoICN ⟨2026, 3, 9⟩ (some ⟨⟨2026, 3, 16⟩, true⟩),
        .esclarecimentos ⟨2026, 3, 9⟩ (some ⟨2026, 3, 16⟩)]) =
      [false, true] ∧
    [1, 2].map (fun d => prazoAprovacaoPaeFindo ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩
      [envioAoICN ⟨2026, 3, 9⟩ (some ⟨⟨2026, 3, 16⟩, true⟩),
        .esclarecimentos ⟨2026, 3, 11⟩ (some ⟨2026, 3, 18⟩)]) =
      [false, true] := by
  decide +kernel

/-- From Monday, 2 March 2026: the plan goes to the ICN until 9 March (5 working days), and the
opinion of the ICN is dispensed with from 24 March (15). -/
example : [9, 10].map (fun d => remessaAoICNATempo ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [23, 24].map (fun d => podeDecidirPaeZcmSemParecer true false ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) =
      [false, true] := by
  decide +kernel

/-! ## Art. 36 — agreements -/

/-- Source: DL 202/2004 [decreto] art. 36 n.ºs 1, 2 e 3 (vigor 1900-01-01). An agreement must identify the properties and
state the period and conditions of renewals; for public land it is signed by the executive body of the public entity; its
period must cover at least the concession sought. -/
def acordoValido (identificaPredios indicaPrazoECondicoesRenovacao : Bool) (terrenoPublico subscritoPeloOrgaoExecutivo : Bool)
    (fimDoAcordo fimDaConcessao : Date) : Bool :=
  identificaPredios && indicaPrazoECondicoesRenovacao && (!terrenoPublico || subscritoPeloOrgaoExecutivo) &&
    fimDaConcessao ≤ fimDoAcordo

/-- Source: DL 202/2004 [decreto] art. 36 n.º 3 (vigor 1900-01-01). An agreement may be renewed automatically only if it
has a specific clause to that effect. -/
def renovacaoAutomaticaDoAcordo (temClausulaEspecifica : Bool) : Bool := temClausulaEspecifica

/-- Source: DL 202/2004 [decreto] art. 36 n.º 4 (vigor 1900-01-01). An agreement with automatic renewal is denounced up to
one year before the end of the concession or renewal. -/
def denunciaDoAcordoATempo (termo denuncia : Date) : Bool := denuncia ≤ mesesAntes termo 12

/-- Source: DL 202/2004 [decreto] art. 36 n.º 6 (vigor 1900-01-01). An applicant that owns the land is exempt from
presenting an earlier agreement. -/
def acordoDispensado (requerenteEProprietario : Bool) : Bool := requerenteEProprietario

/-- An owner needs no agreement; for others the agreement must be valid. -/
def acordoSatisfeito (requerenteEProprietario acordoEValido : Bool) : Bool :=
  acordoDispensado requerenteEProprietario || acordoEValido

theorem proprietario_dispensado (v : Bool) : acordoSatisfeito true v = true := by simp [acordoSatisfeito, acordoDispensado]

/-- An agreement that ends before the concession is invalid, whatever else it says. -/
theorem acordo_curto_invalido (a b c d : Bool) (x y : Date) (h : x < y) : acordoValido a b c d x y = false := by
  unfold acordoValido
  have : ¬ y ≤ x := fun h' => by
    have h1 : y.key ≤ x.key := h'
    have h2 : x.key < y.key := h
    omega
  simp [this]

/-! ## Art. 42 — obligations of holders -/

/-- Source: DL 202/2004 [decreto] art. 42 n.º 1 al. e) (vigor 2018-04-12). The holder reports the annual results of the
previous season (and, for ZCT, the number, nationality and quality of users) to the DGRF until
15 June of each year, or the next working day. -/
def resultadosEntreguesATempo42 (ano : Nat) (entrega : Date) : Bool :=
  entrega ≤ passaFim ⟨ano, 6, 15⟩

/-- Source: DL 202/2004 [decreto] art. 42 n.º 1 al. f) (vigor 2018-04-12). The holder may not allow hunting until the
annual results have been delivered. -/
def cacaPermitidaAposResultados (resultadosEntregues : Bool) : Bool := resultadosEntregues

/-- Source: DL 202/2004 [decreto] art. 42 n.º 1 al. g) (vigor 2018-04-12). In each of the last two years of the
concession the number of sedentary game specimens taken cannot exceed the average of the two years before those two
(reading of "os dois anos precedentes"), except where the DGRF authorises. -/
def limiteSedentarias42g (anteriorA anteriorB abatidoUltimo penultimo : Nat) (autorizadoPelaDGRF : Bool) : Bool :=
  autorizadoPelaDGRF || (2 * abatidoUltimo ≤ anteriorA + anteriorB && 2 * penultimo ≤ anteriorA + anteriorB)

/-- Alternative reading of art. 42 n.º 1 g): each of the last two years is compared with the two years just before it
(`a0`, `a1` before the penultimate year; the penultimate year and `a0` before the last one). -/
def limiteSedentarias42gAno (a0 a1 penultimo ultimo : Nat) (autorizadoPelaDGRF : Bool) : Bool :=
  autorizadoPelaDGRF || (2 * penultimo ≤ a0 + a1 && 2 * ultimo ≤ penultimo + a0)

/-- Source: DL 202/2004 [decreto] art. 42 n.º 2 (vigor 2018-04-12). Concessionaires of ZCA send the DGRF, when there are
changes, the update of the associated hunters, as at 31 May, until 15 June, or the next working
day. -/
def atualizacaoAssociadosATempo (ano : Nat) (houveAlteracoes : Bool) (envio : Date) : Bool :=
  !houveAlteracoes || envio ≤ passaFim ⟨ano, 6, 15⟩

/-- Source: DL 202/2004 [decreto] art. 42 n.º 3 (vigor 2018-04-12). Changes of registered office are communicated to the
DGRF within 90 days of the change; an end on a Sunday or holiday passes. -/
def mudancaSedeComunicadaATempo (mudanca comunicacao : Date) : Bool :=
  comunicacao ≤ fimDoPrazo mudanca 90

/-- Source: DL 202/2004 [decreto] art. 42 n.º 4 (vigor 2018-04-12). On automatic renewal the new
POEC is presented within six months after the end of the period that ended, or the next working
day; a plan filed earlier is in time. Without automatic renewal there is no deadline: the value is
`true` also with significant changes, when a plan is due (`exigeNovoPoec`). -/
def novoPoecATempo (renovacaoAutomatica : Bool) (fimDoPeriodo apresentacao : Date) : Bool :=
  !renovacaoAutomatica ||
    apresentacao ≤ Date.ofDays (roll calendario.opn (addMonths fimDoPeriodo 6).toDays)

/-- Whether a new POEC is required at all. -/
def exigeNovoPoec (alteracaoSignificativa renovacaoAutomatica : Bool) : Bool := alteracaoSignificativa || renovacaoAutomatica

/-- The two readings of art. 42 n.º 1 g) differ. Earlier years 20 and 0 (the most recent of them is 20), penultimate year
10, last year 15: against the average of the two earlier years (10) the last year is too high (30 > 20); but compared year
by year, 15 is within the average of 10 and 20. -/
theorem leituras_42g_diferem :
    limiteSedentarias42g 20 0 15 10 false = false ∧ limiteSedentarias42gAno 20 0 10 15 false = true := by decide

/-- With the DGRF's authorisation neither reading restricts anything. -/
theorem autorizacao_levanta_limite_42g (a b c d : Nat) :
    limiteSedentarias42g a b c d true = true ∧ limiteSedentarias42gAno a b c d true = true := by
  simp [limiteSedentarias42g, limiteSedentarias42gAno]

/-! ## Art. 45 — change of concessionaire -/

/-- Source: DL 202/2004 [decreto] art. 45 n.ºs 1 e 2 (vigor 2011-01-10). The change is requested to the DGRF at the same time
by the interested party and by the concessionaire, and the interested party presents its agreements under art. 36. -/
def mudancaRequeridaValida (requerimentoDoInteressado requerimentoDoConcessionario simultaneos acordosArt36Apresentados : Bool) : Bool :=
  requerimentoDoInteressado && requerimentoDoConcessionario && simultaneos && acordosArt36Apresentados

/-- Source: DL 202/2004 [decreto] art. 45 n.º 3 (vigor 2011-01-10). On the death of a ZCT concessionaire the heirs
communicate the death and their position on the concession to the DGRF within 120 days; an end on
a Sunday or holiday passes. -/
def herdeirosComunicamATempo (obito comunicacao : Date) : Bool :=
  comunicacao ≤ fimDoPrazo obito 120

/-- Source: DL 202/2004 [decreto] art. 45 n.º 4 (vigor 2011-01-10). On a change of concessionaire the rights and duties of
the previous one and the term of the concession are kept: the term does not move. -/
def termoAposMudanca (termoAnterior : Date) : Date := termoAnterior

/-- 15 June 2025 is a Sunday: results and update of associates are in time on the 16th. -/
example : [16, 17].map (fun d => resultadosEntreguesATempo42 2025 ⟨2025, 6, d⟩) = [true, false] ∧
    [16, 17].map (fun d => atualizacaoAssociadosATempo 2025 true ⟨2025, 6, d⟩) =
      [true, false] := by
  decide +kernel

/-- Registered office moved on 2 March 2026 and death on 31 January 2026: both periods end on
Sunday, 31 May, so 1 June is in time. -/
example : [1, 2].map (fun d => mudancaSedeComunicadaATempo ⟨2026, 3, 2⟩ ⟨2026, 6, d⟩) =
      [true, false] ∧
    [1, 2].map (fun d => herdeirosComunicamATempo ⟨2026, 1, 31⟩ ⟨2026, 6, d⟩) = [true, false] := by
  decide +kernel

/-- Period ended on 30 November 2025: the six months end on Saturday, 30 May 2026, and pass to 1
June. A plan filed on 20 November 2025 is in time. -/
example : novoPoecATempo true ⟨2025, 11, 30⟩ ⟨2025, 11, 20⟩ = true ∧
    [1, 2].map (fun d => novoPoecATempo true ⟨2025, 11, 30⟩ ⟨2026, 6, d⟩) = [true, false] := by
  decide +kernel

/-! ## Arts. 52 and 53 — non-hunting land and protection areas -/

/-- Source: DL 202/2004 [decreto] art. 52 n.º 1 al. d) (vigor 1900-01-01). An enclave or land bordering other hunting
arrangements is non-hunting land if its area does not exceed 10% of the total area of the zone, up to a maximum of 50 ha. -/
def enclaveNaoCinegetico (areaHa areaTotalZonaHa : Nat) : Bool := 10 * areaHa ≤ areaTotalZonaHa && areaHa ≤ 50

/-- Largest enclave area (in tenths of hectare, to avoid division) that is non-hunting in a zone: `min (total/10, 50)`. -/
def maxEnclaveHa (areaTotalZonaHa : Nat) : Nat := min (areaTotalZonaHa / 10) 50

theorem enclave_limite (a t : Nat) : enclaveNaoCinegetico a t = true ↔ a ≤ maxEnclaveHa t := by
  unfold enclaveNaoCinegetico maxEnclaveHa
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- The 50 ha cap bites only for zones of 500 ha or more; below that 10% governs. -/
theorem enclave_cap (t : Nat) : maxEnclaveHa t = 50 ↔ 500 ≤ t := by
  unfold maxEnclaveHa; omega

/-- Kinds of non-hunting land of art. 52 n.º 1. -/
inductive TerrenoNaoCinegetico where
  | areaProtecao | areaRefugio | campoTreino | enclaveOuConfinante | zonaInterditaAreaClassificada | zonaPorDespacho
  deriving DecidableEq, Repr

/-- Source: DL 202/2004 [decreto] art. 52 n.º 2 (vigor 1900-01-01). Signing is the managing entity's responsibility for
enclaves, land bordering other arrangements and training fields, and for all land that is the subject of a despacho made at
the entity's request (`aRequerimentoDaEntidade`). -/
def sinalizacaoDaEntidadeGestora (t : TerrenoNaoCinegetico) (despachoARequerimentoDaEntidade : Bool) : Bool :=
  match t with
  | .enclaveOuConfinante => true
  | .campoTreino => true
  | _ => despachoARequerimentoDaEntidade

/-- Training fields and enclaves are always signed by the managing entity; areas of protection and refuge only if a
despacho made at the entity's request covers them. -/
theorem sinalizacao_area_protecao : sinalizacaoDaEntidadeGestora .areaProtecao false = false ∧
    sinalizacaoDaEntidadeGestora .campoTreino false = true := by decide

/-- Kinds of places of art. 53 n.º 1. -/
inductive LocalProtegido where
  | a_instalacoes | b_povoado | c_viasPrincipais | d_aerodromosCemiteriosEstradas | e_floricolasHorticolasViveiros
  | f_frutiferas | g_aparcamentosGado | h_apiariosPombais | i_zonasMilitaresEnsino | j_olivaisRegaLocalizada
  | l_arvensesFlorestaisJovens | m_albufeiras
  deriving DecidableEq, Repr

/-- Width in metres of the protection strip around each kind of place (0: the place itself). -/
def faixaProtecaoM : LocalProtegido → Nat
  | .a_instalacoes => 500
  | .b_povoado => 250
  | .c_viasPrincipais => 100
  | .h_apiariosPombais => 100
  | _ => 0

/-- Source: DL 202/2004 [decreto] art. 53 n.º 1 (vigor 2011-01-10). `distanciaM` is within the protection strip of the
place (500 m: facilities of al. a; 250 m: povoados; 100 m: main roads and railways, apiaries and dovecotes). For al. e) and
f) the place is protected only in the cultivation period (`emPeriodoDeCultura`; al. f) never covers olive groves); al. m)
only if the reservoir has no plan (POA) and no exception of art. 9 n.ºs 2, 3, 4 applies; al. g) only in the conditions of the portaria. -/
def emAreaDeProtecao (l : LocalProtegido) (distanciaM : Nat) (emPeriodoDeCultura olival albufeiraComPOA excecaoArt9
    condicoesDaPortaria : Bool) : Bool :=
  distanciaM ≤ faixaProtecaoM l &&
    match l with
    | .e_floricolasHorticolasViveiros => emPeriodoDeCultura
    | .f_frutiferas => emPeriodoDeCultura && !olival
    | .g_aparcamentosGado => condicoesDaPortaria
    | .m_albufeiras => !albufeiraComPOA && !excecaoArt9
    | _ => true

/-- Source: DL 202/2004 [decreto] art. 53 n.º 2 (vigor 2011-01-10). The ban on hunting in places
g, h, i, j, l is effective only if the land is signed. The authorisation that n.º 3 asks for the
signs of g) and i) is in `sinalizacaoRegular` and is not asked here. -/
def proibicaoEficaz (l : LocalProtegido) (sinalizado : Bool) : Bool :=
  match l with
  | .g_aparcamentosGado | .h_apiariosPombais | .i_zonasMilitaresEnsino | .j_olivaisRegaLocalizada | .l_arvensesFlorestaisJovens =>
      sinalizado
  | _ => true

/-- Source: DL 202/2004 [decreto] art. 53 n.º 3 (vigor 2011-01-10). Signing of cattle pens and of land in al. i) needs
the DGRF's prior authorisation. -/
def sinalizacaoRegular (l : LocalProtegido) (autorizadaPelaDGRF : Bool) : Bool :=
  match l with
  | .g_aparcamentosGado | .i_zonasMilitaresEnsino => autorizadaPelaDGRF
  | _ => true

/-- Hunting is forbidden in a protection area when it covers the point and the ban is effective. -/
def cacaProibidaEmAreaProtecao (l : LocalProtegido) (distanciaM : Nat) (emPeriodoDeCultura olival albufeiraComPOA excecaoArt9
    condicoesDaPortaria sinalizado : Bool) : Bool :=
  emAreaDeProtecao l distanciaM emPeriodoDeCultura olival albufeiraComPOA excecaoArt9 condicoesDaPortaria && proibicaoEficaz l sinalizado

/-- Unsigned land of kinds g, h, i, j, l is never a protection area in practice: the ban is not effective. -/
theorem sem_sinal_sem_proibicao (l : LocalProtegido) (d : Nat) (a b c e f : Bool)
    (hl : l = .g_aparcamentosGado ∨ l = .h_apiariosPombais ∨ l = .i_zonasMilitaresEnsino ∨ l = .j_olivaisRegaLocalizada ∨ l = .l_arvensesFlorestaisJovens) :
    cacaProibidaEmAreaProtecao l d a b c e f false = false := by
  rcases hl with rfl | rfl | rfl | rfl | rfl <;> simp [cacaProibidaEmAreaProtecao, proibicaoEficaz]

/-- The 250 m strip of art. 53 n.º 1 b) includes the edge of the povoado (distance 0) and stops after 250 m. -/
theorem povoado_250 : emAreaDeProtecao .b_povoado 250 false false false false false = true ∧
    emAreaDeProtecao .b_povoado 251 false false false false false = false := by decide

/-! ## Art. 66 — hunting licence -/

/-- Source: DL 202/2004 [decreto] art. 66 n.º 1 al. a) (vigor 1900-01-01). "Mais de 16 anos": the date is after the 16th
birthday. -/
def maisDe16Anos (nascimento hoje : Date) : Bool := ⟨nascimento.y + 16, nascimento.m, nascimento.d⟩ < hoje

/-- Source: DL 202/2004 [decreto] art. 66 n.º 1 (vigor 1900-01-01). The licence may be issued only to persons over 16, with
no psychic anomaly or organic or physiological deficiency that makes hunting dangerous, not under a prohibition from
hunting, and approved in the examination. -/
def podeEmitirCartaDeCacador (nascimento hoje : Date) (anomaliaOuDeficienciaPerigosa proibidoDeCacar aprovadoNoExame : Bool) : Bool :=
  maisDe16Anos nascimento hoje && !anomaliaOuDeficienciaPerigosa && !proibidoDeCacar && aprovadoNoExame

/-- On the 16th birthday itself the person has 16 completed years but is not yet "over 16": the licence is refused. -/
theorem idade16_leituras :
    podeEmitirCartaDeCacador ⟨2000, 5, 10⟩ ⟨2016, 5, 10⟩ false false true = false ∧
    podeEmitirCartaDeCacador ⟨2000, 5, 10⟩ ⟨2016, 5, 11⟩ false false true = true := by decide

/-! ## Art. 68 — examination jury -/

/-- Source: DL 202/2004 [decreto] art. 68 n.ºs 1 e 3 (vigor 2005-11-29). The jury has a DGRF representative and a
representative of the hunters' OSC (who, if absent, is replaced by a DGRF representative); the DGRF may ask the GNR for
representatives. -/
def juriComposto (representantesDGRF representantesOSC : Nat) : Bool :=
  1 ≤ representantesDGRF && (representantesOSC ≥ 1 || 2 ≤ representantesDGRF)

/-- Source: DL 202/2004 [decreto] art. 68 n.º 2 (vigor 2005-11-29). The DGRF representative presides and has the casting
vote: the decision follows the majority and a tie goes the way the president votes. -/
def decisaoDoJuri (votosAFavor votosContra : Nat) (presidenteVotaAFavor : Bool) : Bool :=
  if votosContra < votosAFavor then true else if votosAFavor < votosContra then false else presidenteVotaAFavor

/-- Source: DL 202/2004 [decreto] art. 68 n.º 4 (vigor 2005-11-29). Appeal to the director-geral dos Recursos Florestais
within 15 working days after the result is communicated to the examinee. -/
def recursoDoExameATempo (comunicacao recurso : Date) : Bool :=
  recurso ≤ fimDiasUteis comunicacao 15

/-- Result communicated on Monday, 2 March 2026: the appeal may be filed until 23 March. -/
example : [23, 24].map (fun d => recursoDoExameATempo ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- A jury of two members never ties on a majority except when split, and then the president decides. -/
theorem voto_de_qualidade_desempata (a c : Nat) (h : a = c) (p : Bool) : decisaoDoJuri a c p = p := by
  subst h; simp [decisaoDoJuri]

theorem juri_maioria (a c : Nat) (p : Bool) : decisaoDoJuri a c p = true ↔ (c < a ∨ (a = c ∧ p = true)) := by
  unfold decisaoDoJuri
  by_cases h1 : c < a
  · simp [h1]
  · by_cases h2 : a < c
    · simp [h1, h2]; omega
    · have : a = c := by omega
      simp [this]

end Law.Acts.DL_202_2004.P001
