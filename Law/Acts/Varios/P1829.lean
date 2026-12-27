import Law.Common
import Law.Prazos.Suspensos

/-!
# Varios 1829: Lei 36/2003 (EUROJUST national member), Lei 56/2012 (Lisbon parish reform), Lei 3/2015 (técnico de
cadastro predial), Lei 21/2019 (PNR data), Lei 46/2020 (antigos combatentes) and Portaria 403-B/2015 (contrastaria
fees)

## Articles formalized
* Lei 36/2003 art. 3 (three-name proposal, four-year renewable commissions, CSMP refusal only on legal impediment,
  place of work, removal before term needs prior notice to the Council); art. 8 (urgency powers when the competent
  judicial authority cannot be reached; communication within 48 hours).
* Lei 56/2012 art. 10 (installing commissions during the six months before the end of the mandate; Parque das
  Nações composition with citizens outnumbering the six other members); art. 14 (delegation agreements: AM
  authorisation, at least two years, as a rule the mandate's length); art. 17 (per-parish amounts of n.º 1 and
  n.º 2, CPI update, monthly transfer by the 15th); art. 18 (entry into force five days after publication).
* Lei 3/2015 art. 3 (access routes to the activity; 100 to 200 hour complementary course); art. 6 (10-year
  credential, lapse, 30-day communication, conditions for EU professionals); art. 10 (10-year archive); art. 11
  (coima 1 500-3 740 €, negligence halved, attempt, 40/60 split); art. 12 (interdiction up to five years);
  art. 16 (90-day deadline for complementary legislation).
* Lei 21/2019 art. 2 (intra/extra-EU flight, passenger, serious crime); art. 3 n.º 5 (60/40 split); art. 4
  (operating carrier, multi-stop recipients, 24-48 h window, push at flight closure, immediate push on request);
  art. 11 (five-year retention, masking after six months, disclosure of full data, deletion and its exception);
  art. 13 (five-year retention of records); art. 17 (secure common protocols mandatory one year after adoption);
  art. 19 (coimas per trip, format coima, 60/40 split).
* Lei 46/2020 art. 9 (180-day CGA review deadline); anexo art. 16-A (pensioners' medicines, homogeneous-group cap,
  90 % for psychotropics of non-pensioners, portaria during 2024).
* Portaria 403-B/2015 art. 3 (250 € + 25 € per accessory section, halved until 2020-12-31); art. 6 (assay and
  hallmarking fees per started weight unit, bars, watches); art. 13 (verification = 50 % of the fee).

## Modelling choices and readings
* Money in cents; the contrastaria per-weight fees (0,5724 € etc.) are in 10⁻⁴ € (`DeciCents`), verification fees
  (half of those) in 10⁻⁵ € so nothing is rounded. Weights in milligrams; «por cada grama ou fração» = ceiling.
* Calendar months / years are added with a local `addMonths` (day clamped to the month's length); hours are `Nat`.
* The fixed date for an act of Lei 56/2012 art. 17 n.º 4 passes from a Sunday or holiday to the next
  working day (`passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296); a Saturday does not move it.
  The other reading, that the named day is the last one even then, is not followed. Municipal
  holidays are not in the calendar, and the periods in days, months and years are not moved.
* Entry-into-force dates of Lei 3/2015 and Lei 46/2020, mandate end dates, the CPI rate and the Lei 3/2015 art. 9
  fees, and the Portaria art. 7 / 8 fees are parameters (not read in this session).
* Lei 36/2003 art. 8 n.º 4 and 5: the urgency powers exist only when there is urgency AND the competent authority
  cannot be identified or contacted in time; every act so done must be communicated within 48 hours.
* Lei 56/2012 art. 14 n.º 4: «em regra ... coincidente com a duração do mandato» is encoded as: coincide with the
  end of the mandate, or a named justification for departing from the rule; «em caso algum ... inferior a dois anos»
  is absolute.
* Lei 21/2019 art. 2 d), e): a flight is classified as a whole (origin, destination, stops), not leg
  by leg. The other reading is in Findings.
* Lei 46/2020 art. 16-A n.º 3: the base to which the 90 % applies is an input (price or reference price).
* Lei 3/2015 art. 11 n.º 3: the «especial atenuação» of an attempt follows the general regime (not read); only
  the consummated frame it starts from is encoded.

## Notes (not findings)
* Lei 56/2012 art. 17 n.º 1 t) is printed «2 550.779,06» in the DB (dot for space); read as 2 550 779,06 €.
* Lei 56/2012 art. 17: total of n.º 1 = 68 986 025,13 €, of n.º 2 = 11 002 333,62 € (`total17_1`, `total17_2`).
* Lei 56/2012 art. 14: an agreement made less than 24 months before the end of the mandate cannot coincide with it
  and must rely on the «em regra» exception (`acordo_tardio_excecao`); harmless given «em regra».
* Lei 21/2019 art. 3 n.º 5 and art. 19 n.º 5 state the same 60/40 split: redundancy.
* Lei 21/2019 art. 19 n.º 2 cites «n.º 5 do artigo 4.º» for the format; art. 4 n.º 5 is about API data, the format
  rule is art. 4 n.º 6. Art. 17 (also cited) still gives the format, so the coima keeps its object: a slip.
* Lei 21/2019 art. 13 n.º 7 sets five years for «os registos a que se referem os n.os 2 e 3»; n.º 2 is the PUC-CPI's
  copy of documentation; the n.º 1 documentation has no stated period. Encoded literally.
* Lei 21/2019 art. 19 n.º 3: negligence is punishable with no reduction of the frame stated in the article.

## Findings
* `voo_fora_de_ambas`, `voo_sem_obrigacao` (depend on the reading): Lei 21/2019 art. 4 n.º 1 has the
  carriers transfer «os dados PNR dos voos extra-UE e intra-UE». Take a flight from another Member
  State to Portugal with a stop in a third country. If a flight is classified as a whole, it is not
  intra-UE (art. 2 e): «sem escala no território de um país terceiro») nor extra-UE (art. 2 d): «a
  partir de um país terceiro e programado para aterrar no território nacional», or from Portugal and
  «programado para aterrar num país terceiro»), and its data fall outside the duty. If it is
  classified leg by leg, the leg that reaches Portugal starts in a third country and is extra-UE,
  its data are transferred and the defect disappears. No paragraph says which: art. 4 n.º 3 deals
  only with stops «em aeroportos de diferentes Estados-Membros».

## Left out
Competences with no decidable condition (Lei 36/2003 art. 8 n.º 2, 3, 6, 7; Lei 21/2019 art. 3 n.º 1-4, 6-9,
art. 13 n.º 1-6, 8-9; Lei 3/2015 art. 10 n.º 1-3, art. 11 n.º 4, 6-9); Lei 3/2015 art. 3 n.º 4 (pointer to
DL 72/2023); Lei 56/2012 art. 10 n.º 2, 5 (tasks).
-/

namespace Law.Acts.Varios.P1829

open Law

def euro : Cents := 100

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar months, clamping the day. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) - k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Lei 36/2003 -/

/-- Source: Lei 36/2003 [corpo] art. 3 n.º 1 (vigor 2014-04-16). The PGR proposes three MP magistrates; the national
member appointed by the two ministers must be one of them. -/
def nomeacaoMembroValida (proposta : List Nat) (nomeado : Nat) (todosMP : Bool) : Bool :=
  proposta.length == 3 && proposta.Nodup && todosMP && proposta.contains nomeado

/-- Source: Lei 36/2003 [corpo] art. 3 n.º 3 (vigor 2014-04-16). Four-year commission, renewable for identical
periods: end of the term after `renovacoes` renewals. No vacancy is opened at origin. -/
def fimMandato (inicio : Date) (renovacoes : Nat) : Date := addMonths inicio (48 * (renovacoes + 1))

/-- Source: Lei 36/2003 [corpo] art. 3 n.º 4 (vigor 2014-04-16). The CSMP may refuse authorisation only when there
is a legal impediment. -/
def csmpPodeRecusar (impedimentoLegal : Bool) : Bool := impedimentoLegal

/-- Source: Lei 36/2003 [corpo] art. 3 n.º 5 (vigor 2014-04-16). Place of work: national member at EUROJUST's seat;
deputies and assistants in national territory or at the seat. -/
inductive Cargo | membro | adjunto | assistente deriving DecidableEq
inductive Local | sede | territorioNacional deriving DecidableEq

def localPermitido : Cargo → Local → Bool
  | .membro, l => l == .sede
  | _, _ => true

/-- Source: Lei 36/2003 [corpo] art. 3 n.º 7 (vigor 2014-04-16). Removal before the end of the term is lawful only
after prior notification of the Council with reasons. -/
def afastamentoLicito (antesDoTermo notificacaoPreviaComRazoes : Bool) : Bool :=
  !antesDoTermo || notificacaoPreviaComRazoes

/-- Source: Lei 36/2003 [corpo] art. 8 n.º 4 (vigor 2014-04-16). The urgency powers a) to d) are available only when
there is urgency and the competent judicial authority cannot be identified or contacted in time. -/
def poderesUrgencia (urgencia autoridadeContactavelEmTempo : Bool) : Bool :=
  urgencia && !autoridadeContactavelEmTempo

/-- Source: Lei 36/2003 [corpo] art. 8 n.º 5 (vigor 2014-04-16). An act done under n.º 4 is communicated to the
competent authority as soon as possible and at most 48 hours after it (hours since the act). -/
def comunicacaoTempestiva (horasDesdeAto : Nat) : Bool := horasDesdeAto ≤ 48

/-- An urgency act is only regular if both the n.º 4 conditions held and the n.º 5 communication was on time. -/
def atoUrgenciaRegular (urgencia contactavel : Bool) (horas : Nat) : Bool :=
  poderesUrgencia urgencia contactavel && comunicacaoTempestiva horas

theorem urgencia_exige_incontactavel (u : Bool) (h : Nat) : atoUrgenciaRegular u true h = false := by
  cases u <;> rfl

/-! ## Lei 56/2012 -/

/-- Source: Lei 56/2012 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The installing commissions work during the six
months preceding the end of the current mandate. -/
def comissaoEmFuncoes (termoMandato hoje : Date) : Bool :=
  decide (subMonths termoMandato 6 ≤ hoje) && decide (hoje < termoMandato)

/-- Source: Lei 56/2012 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Parque das Nações commission: one member each from
the CM and AM of Lisbon, the CM and AM of Loures, the origin juntas and the origin assembleias (six), plus citizen
voters in a number greater than the other members. -/
def membrosInstitucionaisPN : Nat := 6

def comissaoParqueNacoesValida (cidadaos : Nat) : Bool := cidadaos > membrosInstitucionaisPN

/-- The Parque das Nações commission has at least 13 members, at least 7 of them citizens. -/
theorem parqueNacoes_minimo (c : Nat) (h : comissaoParqueNacoesValida c = true) :
    7 ≤ c ∧ 13 ≤ c + membrosInstitucionaisPN := by
  simp [comissaoParqueNacoesValida, membrosInstitucionaisPN] at h ⊢; omega

/-- Source: Lei 56/2012 [corpo] art. 10 n.º 3 (vigor 1900-01-01). For merged parishes: the presidents of the merged
juntas plus one AM Lisbon representative. -/
def comissaoFusaoTamanho (freguesiasFundidas : Nat) : Nat := freguesiasFundidas + 1

/-- Source: Lei 56/2012 [corpo] art. 14 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). A delegation agreement is valid when
the AM authorised it, it lasts at least two years, and as a rule it ends with the mandate (else a justification). -/
def acordoDelegacaoValido (autorizacaoAM : Bool) (inicio fim termoMandato : Date) (justificacaoExcecao : Bool) :
    Bool :=
  autorizacaoAM && decide (addMonths inicio 24 ≤ fim) && (decide (fim = termoMandato) || justificacaoExcecao)

/-- An agreement started less than two years before the end of the mandate can only be valid through the «em regra»
exception. -/
theorem acordo_tardio_excecao (a : Bool) (i f t : Date) (hlate : t < addMonths i 24) :
    acordoDelegacaoValido a i f t false = false := by
  unfold acordoDelegacaoValido
  by_cases h1 : addMonths i 24 ≤ f
  · have : f ≠ t := by
      intro e; subst e
      exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hlate h1)
    simp [h1, this]
  · simp [h1]

/-- Source: Lei 56/2012 [corpo] art. 17 n.º 1 (vigor 2024-01-01). 2015 financial resources per parish a) to x), in
cents (t) Carnide printed «2 550.779,06», read as 2 550 779,06 €). -/
def recursos17_1 : List Cents :=
  [295214238, 172907265, 211961553, 388289331, 285800474, 342493819, 399021680, 243778848, 226947303, 458090553,
   273390543, 210590513, 305274161, 297685974, 172001358, 225013178, 345626162, 229126990, 345760715, 255077906,
   272151213, 438207511, 168476347, 335714878]

/-- Source: Lei 56/2012 [corpo] art. 17 n.º 2 (vigor 2024-01-01). Annual State-budget reinforcement for legal salary
increases, per parish a) to x), in cents. -/
def reforco17_2 : List Cents :=
  [44245310, 22417623, 34216373, 79641557, 27727061, 53094371, 53684309, 46605059, 31266685, 75511995, 42475497,
   40115747, 52504434, 69022683, 30086810, 37166060, 41295622, 30086810, 58403809, 40115747, 61353496, 52504434,
   40115747, 36576123]

theorem total17_1 : recursos17_1.length = 24 ∧ recursos17_1.sum = 6898602513 := by decide +kernel
theorem total17_2 : reforco17_2.length = 24 ∧ reforco17_2.sum = 1100233362 := by decide +kernel

/-- Source: Lei 56/2012 [corpo] art. 17 n.º 3 (vigor 2024-01-01). Annual amount: the n.º 1 + n.º 2 value updated by
the AML annual CPI variation `ipc` (milli-percent) of the year before the budget, exact in 10⁻⁵ cent. -/
def montanteAtualizadoX100000 (i : Nat) (ipc : Rate) : Int :=
  ((recursos17_1.getD i 0) + (reforco17_2.getD i 0)) * (100000 + ipc)

/-- Source: Lei 56/2012 [corpo] art. 17 n.º 4 (vigor 2024-01-01). Monthly transfer by the 15th of each month. -/
def prazoTransferencia17 (ano mes : Nat) : Date := Law.Prazos.passaFim ⟨ano, mes, 15⟩

/-- 15 November 2026 is a Sunday. -/
example : prazoTransferencia17 2026 11 = ⟨2026, 11, 16⟩ := by decide +kernel

/-- Source: Lei 56/2012 [corpo] art. 18 n.º 1 (vigor 1900-01-01). In force five days after publication
(DR 2012-11-08). -/
def publicacao56_2012 : Date := ⟨2012, 11, 8⟩
def vigor56_2012 : Date := publicacao56_2012.addDays 5

theorem vigor56_2012_eq : vigor56_2012 = ⟨2012, 11, 13⟩ := by decide +kernel

/-- Source: Lei 56/2012 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Full effects only after the next local elections. -/
def eficaciaPlena (eleicoesAutarquicasRealizadas : Bool) : Bool := eleicoesAutarquicasRealizadas

/-! ## Lei 3/2015 -/

/-- Inputs for access to the activity of técnico de cadastro predial. -/
structure Candidato where
  cursoCETouTeSP : Bool          -- n.º 1: CET or TeSP in cadastro predial
  ensinoSuperiorRelevante : Bool -- n.º 2 a)
  formacaoComplementar : Bool    -- n.º 2 a), b)
  anosExperienciaReconhecida : Nat -- n.º 2 b), at the law's entry into force, recognised by DGT
  nacionalUEouEEE : Bool         -- n.º 2 c)
  qualificacoesReconhecidas : Bool -- n.º 2 c), Lei 9/2009

/-- Source: Lei 3/2015 [corpo] art. 3 n.º 1, n.º 2 (vigor 1900-01-01). Who may exercise the activity: CET/TeSP, or
degree + complementary course, or ≥ 5 years recognised experience + complementary course, or EU/EEA national with
recognised qualifications (d) revoked). -/
def podeExercer (c : Candidato) : Bool :=
  c.cursoCETouTeSP
  || (c.ensinoSuperiorRelevante && c.formacaoComplementar)
  || (decide (5 ≤ c.anosExperienciaReconhecida) && c.formacaoComplementar)
  || (c.nacionalUEouEEE && c.qualificacoesReconhecidas)

/-- Source: Lei 3/2015 [corpo] art. 3 n.º 3 (vigor 1900-01-01). The complementary course lasts between 100 and 200
hours. -/
def duracaoCursoValida (horas : Nat) : Bool := 100 ≤ horas && horas ≤ 200

/-- The complementary course is never enough alone: it needs a degree or five years' experience. -/
theorem formacao_sozinha_insuficiente (anos : Nat) (h : anos < 5) :
    podeExercer ⟨false, false, true, anos, false, false⟩ = false := by
  simp [podeExercer]; omega

/-- Source: Lei 3/2015 [corpo] art. 6 n.º 2, n.º 4 (vigor 1900-01-01). The DGT credential is renewed every 10 years
and lapses automatically if renewal is not requested or the art. 9 b) fee is not paid. -/
def credencialValida (emissao hoje : Date) (renovacaoRequerida taxaPaga : Bool) : Bool :=
  decide (hoje < addMonths emissao 120) || (renovacaoRequerida && taxaPaga)

/-- Source: Lei 3/2015 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Schools and trainers tell the DGT within 30 days who
completed the courses. -/
def prazoComunicacaoDGT (conclusao : Date) : Date := conclusao.addDays 30

/-- Regime under which an EU/EEA professional (art. 3 n.º 2 c)) operates. -/
inductive RegimeUE | livrePrestacao | estabelecimento deriving DecidableEq

/-- Source: Lei 3/2015 [corpo] art. 6 n.º 3, n.º 6 (vigor 1900-01-01). Listing of an art. 3 n.º 2 c) professional:
fee of art. 9 a) paid and prior declaration (free provision) or DGT recognition decision (establishment). -/
def inscricaoUEPossivel (taxaPaga : Bool) (r : RegimeUE) (declaracaoRecebida decisaoReconhecimento : Bool) : Bool :=
  taxaPaga && match r with
    | .livrePrestacao => declaracaoRecebida
    | .estabelecimento => decisaoReconhecimento

/-- Source: Lei 3/2015 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Archives of the work kept for at least 10 years:
earliest lawful destruction date. -/
def arquivoDestruivelDesde (trabalho : Date) : Date := addMonths trabalho 120

/-- Source: Lei 3/2015 [corpo] art. 11 n.º 1, n.º 2 (vigor 1900-01-01). Coima frame 1 500 € to 3 740 €; negligence
halves both limits. -/
def coimaMin11 (negligencia : Bool) : Cents := if negligencia then 75000 else 150000
def coimaMax11 (negligencia : Bool) : Cents := if negligencia then 187000 else 374000

def coimaValida11 (negligencia : Bool) (c : Cents) : Bool :=
  decide (coimaMin11 negligencia ≤ c) && decide (c ≤ coimaMax11 negligencia)

/-- Source: Lei 3/2015 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Attempt: the frame of the consummated offence, before
the general special attenuation. -/
def coimaTentativaBase (negligencia : Bool) : Cents × Cents := (coimaMin11 negligencia, coimaMax11 negligencia)

/-- Source: Lei 3/2015 [corpo] art. 11 n.º 5 (vigor 1900-01-01). Proceeds: 40 % DGT, 60 % State (exact, ×100). -/
def repartoDGTx100 (c : Cents) : Int := c * 40
def repartoEstadoX100 (c : Cents) : Int := c * 60

theorem reparto11_total (c : Cents) : repartoDGTx100 c + repartoEstadoX100 c = c * 100 := by
  simp [repartoDGTx100, repartoEstadoX100]; unfold Cents at *; omega

/-- The negligent and the intentional frames overlap on 1 500 € to 1 870 €. -/
theorem coima11_sobreposicao (c : Cents) :
    (coimaValida11 true c = true ∧ coimaValida11 false c = true) ↔ (150000 ≤ c ∧ c ≤ 187000) := by
  simp [coimaValida11, coimaMin11, coimaMax11]; unfold Cents at *; omega

/-- Source: Lei 3/2015 [corpo] art. 12 (vigor 1900-01-01). Accessory interdiction of up to five years from the final
conviction, with suspension of the listing for the same period (months). -/
def interdicaoValida (meses : Nat) : Bool := meses ≤ 60

def fimInterdicao (decisaoDefinitiva : Date) (meses : Nat) : Date := addMonths decisaoDefinitiva (min meses 60)

/-- Source: Lei 3/2015 [corpo] art. 16 (vigor 1900-01-01). Complementary legislation within 90 days of entry into
force (entry date is a parameter). -/
def prazoLegislacaoComplementar (entradaVigor : Date) : Date := entradaVigor.addDays 90

/-! ## Lei 21/2019 -/

/-- Where an airport lies. -/
inductive Territorio | nacional | outroEM | terceiro deriving DecidableEq

/-- A scheduled flight as a whole: origin, destination and stops. -/
structure Voo where
  origem : Territorio
  destino : Territorio
  escalas : List Territorio

/-- Source: Lei 21/2019 [decreto] art. 2 d) (vigor 1900-01-01). Extra-UE flight: from a third country to national
territory, or from national territory to a third country, stops of any kind included. -/
def vooExtraUE (v : Voo) : Bool :=
  (v.origem == .terceiro && v.destino == .nacional) || (v.origem == .nacional && v.destino == .terceiro)

/-- Source: Lei 21/2019 [decreto] art. 2 e) (vigor 1900-01-01). Intra-UE flight: from a Member State to national
territory or from national territory to Member States, with no stop in a third country. -/
def vooIntraUE (v : Voo) : Bool :=
  ((v.origem != .terceiro && v.destino == .nacional) || (v.origem == .nacional && v.destino != .terceiro))
  && !v.escalas.contains .terceiro

/-- Source: Lei 21/2019 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The carrier must push PNR data of extra-UE and
intra-UE flights (to the extent collected). -/
def obrigacaoTransferencia (v : Voo) (dadosRecolhidos : Bool) : Bool :=
  (vooExtraUE v || vooIntraUE v) && dadosRecolhidos

/-- Finding (depends on the reading): classified as a whole, a flight from another Member State to
Portugal with a stop in a third country is neither intra-UE nor extra-UE. There is no defect if it
is classified leg by leg, since the last leg starts in a third country. -/
theorem voo_fora_de_ambas :
    let v : Voo := ⟨.outroEM, .nacional, [.terceiro]⟩
    vooExtraUE v = false ∧ vooIntraUE v = false := by decide

/-- Finding (depends on the reading): classified as a whole, that flight is outside the transfer
duty of art. 4 n.º 1. Classified leg by leg, its last leg is inside it. -/
theorem voo_sem_obrigacao :
    obrigacaoTransferencia ⟨.outroEM, .nacional, [.terceiro]⟩ true = false := by decide

/-- The same itinerary inbound from a third country with a Member-State stop is covered (extra-UE). -/
theorem voo_simetrico_coberto :
    obrigacaoTransferencia ⟨.terceiro, .nacional, [.outroEM]⟩ true = true := by decide

/-- Source: Lei 21/2019 [decreto] art. 2 f) (vigor 1900-01-01). Passenger: a person carried with the carrier's
consent (listed), crew excluded, transit included. -/
def passageiro (tripulante naListaPassageiros : Bool) : Bool := !tripulante && naListaPassageiros

/-- Source: Lei 21/2019 [decreto] art. 2 k) (vigor 1900-01-01). Serious crime: listed in annex II and punishable with
a custodial penalty or measure whose maximum is at least three years (months). -/
def criminalidadeGrave (noAnexoII : Bool) (penaMaximaMeses : Nat) : Bool := noAnexoII && decide (36 ≤ penaMaximaMeses)

/-- Source: Lei 21/2019 [decreto] art. 3 n.º 5 (vigor 2023-10-29). Coima proceeds: 60 % State, 40 % PSP (×100). -/
def repartoEstado3x100 (c : Cents) : Int := c * 60
def repartoPSP3x100 (c : Cents) : Int := c * 40

/-- Source: Lei 21/2019 [decreto] art. 4 n.º 2 (vigor 1900-01-01). In code-sharing the operating carrier transfers
the data of all passengers. -/
def obrigado (operadora : Bool) (partilhaCodigo : Bool) (vendeuBilhete : Bool) : Bool :=
  if partilhaCodigo then operadora else operadora || vendeuBilhete

/-- Source: Lei 21/2019 [decreto] art. 4 n.º 3 (vigor 1900-01-01). With stops in airports of different Member States,
data of all passengers go to the GIP and to the PIU of each such Member State: number of recipients. -/
def destinatarios (estadosMembrosEscala : List Nat) : Nat := 1 + estadosMembrosEscala.eraseDups.length

/-- Source: Lei 21/2019 [decreto] art. 4 n.º 8 a) (vigor 1900-01-01). First push: 24 to 48 hours before scheduled
departure. -/
def primeiraTransferenciaTempestiva (horasAntesPartida : Nat) : Bool :=
  24 ≤ horasAntesPartida && horasAntesPartida ≤ 48

/-- Source: Lei 21/2019 [decreto] art. 4 n.º 8 b), n.º 9, n.º 10 (vigor 1900-01-01). The carrier complied when both
pushes were made (the second at flight closure, possibly only an update), and, on a GIP request for a specific
threat, the data were sent immediately whatever the schedule. -/
def cumpriuTransferencias (horasAntes : Option Nat) (aposEncerramento : Bool)
    (pedidoGIP respostaImediata : Bool) : Bool :=
  (match horasAntes with | some h => primeiraTransferenciaTempestiva h | none => false)
  && aposEncerramento && (!pedidoGIP || respostaImediata)

theorem transferencia_72h_tarde_demais : cumpriuTransferencias (some 72) true false false = false := by decide

/-- Data lifecycle state under art. 11. -/
inductive EstadoPNR | integral | mascarado | apagado | conservadoAutoridade deriving DecidableEq

/-- Source: Lei 21/2019 [decreto] art. 11 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). Kept five years from transfer;
masked six months after transfer; erased at the end of the five years unless transferred to a competent authority
for a concrete case (then that authority's law governs). -/
def estadoPNR (transferencia hoje : Date) (casoConcretoAutoridade : Bool) : EstadoPNR :=
  if addMonths transferencia 60 ≤ hoje then
    (if casoConcretoAutoridade then .conservadoAutoridade else .apagado)
  else if addMonths transferencia 6 ≤ hoje then .mascarado
  else .integral

/-- Source: Lei 21/2019 [decreto] art. 11 n.º 3 (vigor 1900-01-01). After six months, full PNR may be disclosed only if
necessary on reasonable grounds for art. 5 n.º 2 b) and, where applicable, authorised by the judicial authority. -/
def divulgacaoIntegralPermitida (transferencia hoje : Date) (necessaria autorizacaoExigida autorizada : Bool) :
    Bool :=
  if addMonths transferencia 6 ≤ hoje then necessaria && (!autorizacaoExigida || autorizada) else true

/-- Source: Lei 21/2019 [decreto] art. 11 n.º 6 (vigor 1900-01-01). A negative result checked by hand may be kept
only while the underlying data are not erased. -/
def resultadoNegativoConservavel (transferencia hoje : Date) (caso : Bool) : Bool :=
  estadoPNR transferencia hoje caso != .apagado

/-- The data are masked strictly before they are erased: the six-month date precedes the five-year date. -/
theorem daysInMonth_le (a b : Nat) : Date.daysInMonth a b ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

theorem key_lt_of_y_lt (s t : Date) (hy : s.y < t.y) (hm : s.m ≤ 12) (hd : s.d ≤ 31) : s < t := by
  show s.key < t.key
  unfold Date.key
  have : s.y * 10000 + 10000 ≤ t.y * 10000 := by omega
  omega

theorem masking_before_erasure (y m d : Nat) :
    addMonths ⟨y, m, d⟩ 6 < addMonths ⟨y, m, d⟩ 60 := by
  apply key_lt_of_y_lt
  · simp only [addMonths]; omega
  · simp only [addMonths]; omega
  · simp only [addMonths]; exact Nat.le_trans (Nat.min_le_right _ _) (daysInMonth_le _ _)

/-- Source: Lei 21/2019 [decreto] art. 13 n.º 7 (vigor 1900-01-01). The records of n.º 2 and n.º 3 are kept for five
years: earliest disposal date. -/
def registosDescartaveisDesde (registo : Date) : Date := addMonths registo 60

/-- Source: Lei 21/2019 [decreto] art. 17 n.º 2, n.º 5 (vigor 1900-01-01). Transfers must use the common secure
protocols from one year after the Commission adopts them; before that (or with none adopted) n.º 1 secure electronic
means suffice. -/
def protocoloComumObrigatorio (adocao : Option Date) (hoje : Date) : Bool :=
  match adocao with
  | some a => decide (addMonths a 12 ≤ hoje)
  | none => false

/-- Source: Lei 21/2019 [decreto] art. 19 n.º 1, n.º 3 (vigor 2023-10-29). Failure to transfer, or incorrect,
incomplete, falsified or late transfer: 20 000 € to 100 000 € per trip; negligence is punishable (no reduction
stated). -/
def coimaViagemValida (c : Cents) : Bool := 2000000 ≤ c && c ≤ 10000000

/-- Source: Lei 21/2019 [decreto] art. 19 n.º 2 (vigor 2023-10-29). Transfer in a format other than the required one:
10 000 € to 50 000 €. -/
def coimaFormatoValida (c : Cents) : Bool := 1000000 ≤ c && c ≤ 5000000

/-- Source: Lei 21/2019 [decreto] art. 19 n.º 1 (vigor 2023-10-29). Total frame for `n` trips. -/
def coimaTotalMin (n : Nat) : Cents := 2000000 * n
def coimaTotalMax (n : Nat) : Cents := 10000000 * n

/-- Source: Lei 21/2019 [decreto] art. 19 n.º 5 (vigor 2023-10-29). Proceeds 60 % State, 40 % PSP (as art. 3 n.º 5). -/
def reparto19 (c : Cents) : Int × Int := (c * 60, c * 40)

theorem reparto19_igual_art3 (c : Cents) : reparto19 c = (repartoEstado3x100 c, repartoPSP3x100 c) := rfl

/-- The format frame overlaps the general frame only on 20 000 € to 50 000 €. -/
theorem coima19_sobreposicao (c : Cents) :
    (coimaViagemValida c = true ∧ coimaFormatoValida c = true) ↔ (2000000 ≤ c ∧ c ≤ 5000000) := by
  simp [coimaViagemValida, coimaFormatoValida]; unfold Cents at *; omega

/-! ## Lei 46/2020 -/

/-- Source: Lei 46/2020 [decreto] art. 9 (vigor 1900-01-01). CGA reviews the files within 180 days of entry into
force (date is a parameter). -/
def prazoRevisaoCGA (entradaVigor : Date) : Date := entradaVigor.addDays 180

/-- Source: Lei 46/2020 [anexo] art. 16-A n.º 1, n.º 2 (vigor 1900-01-01). Pensioner antigo combatente: the State pays
100 % of the part not covered by the SNS; for a medicine in a homogeneous group the State's share is capped at 100 %
of the reference price, and at the PVP if lower. Returns what the State pays. -/
def comparticipacaoPensionista (pvp comparticipacaoSNS : Cents) (grupoHomogeneo : Option Cents) : Cents :=
  match grupoHomogeneo with
  | none => pvp - comparticipacaoSNS + comparticipacaoSNS
  | some precoReferencia => min pvp precoReferencia

/-- What the pensioner pays out of pocket. -/
def encargoPensionista (pvp sns : Cents) (g : Option Cents) : Cents := pvp - comparticipacaoPensionista pvp sns g

theorem encargo_fora_grupo (pvp sns : Cents) : encargoPensionista pvp sns none = 0 := by
  simp [encargoPensionista, comparticipacaoPensionista]

/-- In a homogeneous group the pensioner pays exactly the excess of the PVP over the reference price. -/
theorem encargo_grupo (pvp sns ref : Cents) :
    encargoPensionista pvp sns (some ref) = max 0 (pvp - ref) := by
  simp only [encargoPensionista, comparticipacaoPensionista]; unfold Cents at *; omega

/-- Source: Lei 46/2020 [anexo] art. 16-A n.º 3 (vigor 1900-01-01). Non-pensioner: psychotropics comparticipated at
90 % of the base (exact, ×100). -/
def comparticipacaoPsicofarmacoX100 (pensionista psicofarmaco : Bool) (base : Cents) : Option Int :=
  if !pensionista && psicofarmaco then some (base * 90) else none

/-- Source: Lei 46/2020 [anexo] art. 16-A n.º 4 (vigor 1900-01-01). The implementing portaria is due during 2024. -/
def prazoPortaria16A : Date := ⟨2024, 12, 31⟩

/-! ## Portaria 403-B/2015 -/

/-- Source: Portaria 403-B/2015 [corpo] art. 3 n.º 1, n.º 2 (vigor 2020-07-18). Mera comunicação prévia: 250 € plus
25 € per accessory section, halved until 2020-12-31 (cents, ×2 to stay exact). -/
def taxaComunicacaoX2 (seccoes : Nat) (data : Date) : Int :=
  let t : Int := 25000 + 2500 * seccoes
  if data ≤ ⟨2020, 12, 31⟩ then t else 2 * t

theorem taxa_reduzida_metade (s : Nat) :
    taxaComunicacaoX2 s ⟨2021, 1, 1⟩ = 2 * taxaComunicacaoX2 s ⟨2020, 12, 31⟩ := by
  simp only [taxaComunicacaoX2]
  rw [if_neg (by decide), if_pos (by decide)]

/-- Money in 10⁻⁴ €. -/
abbrev DeciCents := Int

/-- Started units of `unidade` milligrams in `peso` milligrams («ou fração»). -/
def unidadesIniciadas (peso unidade : Nat) : Nat := (peso + unidade - 1) / unidade

inductive Metal | platina | ouro | paladio | prata deriving DecidableEq

/-- Source: Portaria 403-B/2015 [corpo] art. 6 n.º 1) (vigor 2020-07-18). Articles: platinum 0,5724 € per gram or
fraction; gold 0,2553 € per 2 g; palladium 0,1277 € per gram; silver 0,1660 € per 5 g (10⁻⁴ €, weight in mg). -/
def taxaArtigo : Metal → Nat → DeciCents
  | .platina, p => 5724 * unidadesIniciadas p 1000
  | .ouro, p => 2553 * unidadesIniciadas p 2000
  | .paladio, p => 1277 * unidadesIniciadas p 1000
  | .prata, p => 1660 * unidadesIniciadas p 5000

/-- Source: Portaria 403-B/2015 [corpo] art. 6 n.º 2 (vigor 2020-07-18). Bars: platinum or palladium 30 € up to 25 g
+ 3 € per 5 g fraction above; gold 15 € up to 50 g + 1,50 € per 10 g fraction above; silver 10 € up to 500 g + 1 € per
10 g fraction above (10⁻⁴ €, weight in mg). -/
def taxaBarra : Metal → Nat → DeciCents
  | .platina, p | .paladio, p => 300000 + 30000 * unidadesIniciadas (p - 25000) 5000
  | .ouro, p => 150000 + 15000 * unidadesIniciadas (p - 50000) 10000
  | .prata, p => 100000 + 10000 * unidadesIniciadas (p - 500000) 10000

/-- Source: Portaria 403-B/2015 [corpo] art. 6 n.º 3 (vigor 2020-07-18). Watches, per unit: platinum 50 €, gold and
palladium 20 €, silver 5 € (10⁻⁴ €). -/
def taxaRelogio : Metal → DeciCents
  | .platina => 500000
  | .ouro | .paladio => 200000
  | .prata => 50000

theorem unidadesIniciadas_mono (u : Nat) {p q : Nat} (h : p ≤ q) :
    unidadesIniciadas p u ≤ unidadesIniciadas q u :=
  Nat.div_le_div_right (by omega)

/-- Article fees never decrease with weight. -/
theorem taxaArtigo_mono (m : Metal) {p q : Nat} (h : p ≤ q) : taxaArtigo m p ≤ taxaArtigo m q := by
  cases m <;> simp only [taxaArtigo] <;>
    exact Int.mul_le_mul_of_nonneg_left (Int.ofNat_le.mpr (unidadesIniciadas_mono _ h)) (by decide)

/-- Bar fees never decrease with weight. -/
theorem taxaBarra_mono (m : Metal) {p q : Nat} (h : p ≤ q) : taxaBarra m p ≤ taxaBarra m q := by
  cases m <;> simp only [taxaBarra] <;>
    exact Int.add_le_add_left (Int.mul_le_mul_of_nonneg_left
      (Int.ofNat_le.mpr (unidadesIniciadas_mono _ (Nat.sub_le_sub_right h _))) (by decide)) _

/-- One milligram over the threshold triggers a full extra fraction: a 25,001 g platinum bar pays 33 €. -/
theorem barra_platina_degrau : taxaBarra .platina 25000 = 300000 ∧ taxaBarra .platina 25001 = 330000 := by decide

/-- Source: Portaria 403-B/2015 [corpo] art. 13 (vigor 1900-01-01). Verification of a control mark: 50 % of the art. 6
fee (or of the art. 7 n.º 1-3 / art. 8 n.º 1-2 fee, given as input in 10⁻⁴ €); result in 10⁻⁵ € (exact). -/
def taxaVerificacao (taxaBase : DeciCents) : Int := taxaBase * 5

theorem verificacao_metade (m : Metal) (p : Nat) :
    2 * taxaVerificacao (taxaArtigo m p) = 10 * taxaArtigo m p := by
  simp only [taxaVerificacao]; unfold DeciCents at *; omega

end Law.Acts.Varios.P1829
