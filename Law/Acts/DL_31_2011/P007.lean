import Law.Common

/-!
# Decreto-Lei n.º 31/2011 (regime jurídico da exploração do jogo do bingo), batch 007

## Articles formalized
* [corpo] 9: caução of 250 € per seat of the hall's lotação with a 50 000 € floor; the admissible forms (deposit or
  autonomous bank guarantee); the 30-day reinforcement period from notification and the consequences of failure.
* [corpo] 12: ancillary activities (restaurant/bar, animation, at most 10 amusement machines), the "no compromise of
  bingo as main activity" condition, prior authorization, the 15-day decision period, authorized cession.
* [corpo] 14: temporary closure up to 6 accumulated months a year; 12 opening hours a day (+3 for the electronic-bingo
  division); 8 days' notice of the schedule; closing announced at least 10 minutes before the end.
* [corpo] 15: access only from 18; refusal of inconvenient persons; ID checks.
* [corpo] 16: removal of offenders, communication within 24 hours, confirmation = preventive ban.
* [corpo] 19: compulsory chefe de sala; 15-day period to correct staffing failures; forbidden titles.
* [corpo] 26: inventory updated every two years; window for the change maps (end of the update year to the end of
  the first semester of the following year).
* [corpo] 27, 28, 29: prize, concessionaire and public-sector shares of gross card revenue; the 30 % local-prize
  share of n.º 3 of art. 27; the consignment of the public residue (10/45/45 or 75/25).
* [corpo] 30: monthly deposit by day 10 of the following month.
* [corpo] 32: access bans up to two years; preventive bans up to one year and only on sufficient indications.
* [corpo] 36: 48-hour cease notice for unlicensed operators; cards delivered only after requisition and payment.
* [corpo] 37, 39: administrative fines (leve 250-2 000 €, grave 2 500-5 000 €, muito grave 5 500-20 000 €), reduced to
  two thirds for negligence and to one half without fault; subsidiary liability of directors; closure of 8 days to
  6 months only for muito grave infractions.
* [corpo] 41, 42, 43, 45: contra-ordenações of employees (200-3 000 €) and of patrons (500-3 740 €, 200-2 500 €,
  30-200 €), reincidence within one year as aggravation, accessory sanctions (90 days, 2 years, 1 year), and the
  60/40 destination of coimas.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Shares are kept exact (`Law.scaled`), never rounded.
* Judgment facts ("idónea", "inconveniente", "indícios suficientes", "comprometer a exploração", "pedido
  fundamentado") are `Bool` inputs.
* "com oito dias de antecedência", "nunca menos de 10 minutos", "no prazo de 30 dias": read as at-least / at-most
  bounds in calendar days (the text does not say working days).
* Art. 27 n.º 1 "são reservadas" fixes 55 % / 60 % for traditional bingo; art. 28 n.º 3 lets the concessionaire raise
  the prize share "por redução do montante da receita que lhes é destinada". The model therefore takes the art. 27
  rate as the minimum prize rate and charges any excess to the concessionaire, so the public residue of art. 29 is
  invariant (`public_share_invariant_fora`). For electronic bingo art. 27 n.º 2 already says "pelo menos 60 %"; if a
  higher rate were set *without* going through art. 28 n.º 3 and the concessionaire still kept 32 %, the public
  residue would shrink (`electronic_readings_differ`). Noted as a reading, not a finding: art. 28 n.º 3 gives the
  coherent route.
* Art. 27 n.º 3 "no mínimo, 30 % da percentagem referida no número anterior": reading A = 30 % of the prize pool
  (18 points of revenue at 60 %); reading B = 30 percentage points of revenue. `local_prize_readings_differ`. Reading A
  is used in `localPrizeOk`.
* Casino halls: art. 28 n.º 2 gives the concessionaire everything not reserved for prizes, so the art. 29 residue is
  zero (`casino_public_share_zero`). This is what the text says; noted, not a finding.
* Art. 37 n.ºs 7-8: the reduced bounds (2/3 and 1/2) are checked by cross-multiplication, so no rounding is assumed.
* Art. 39 n.º 6 "por um período de oito dias a seis meses": end date ≥ start + 8 days and ≤ start + 6 calendar months
  (day clamped to the month's end).
* Art. 41/42: the infraction lists are inductive types; the cross-references to arts. 15, 20, 23 are kept as labels
  only (no claim about the content of arts. 20 and 23, which were not read).

## Findings
None. Notes: `employee_min_eq_patron_minor_max` (the employee who lets a minor in is fined from 200 €, the minor's
own maximum); `accessory_ban_matches_art32` (art. 43 n.º 2 bans fit inside art. 32's two-year / one-year limits).

## Left out
Art. 9 n.º 2 models of SRIJ; art. 12 n.ºs 6/8 instruction contents; art. 36 n.ºs 2, 3, 5, 6 (registers, systems,
material authorization: organisational); art. 39 n.ºs 2-5 (competence, coercive collection, destination of multas
to Turismo de Portugal, kept as a constant only).
-/

namespace Law.Acts.DL_31_2011.P007

open Law

/-! ## Art. 9 — caução -/

/-- Source: DL 31/2011 [corpo] art. 9 n.º 1 (vigor 2015-05-29). Caução per seat of the hall's lotação: 250,00 €. -/
def caucaoPorLugar : Cents := 25000

/-- Source: DL 31/2011 [corpo] art. 9 n.º 1 (vigor 2015-05-29). Floor of the caução: 50 000,00 €. -/
def caucaoMinima : Cents := 5000000

/-- Source: DL 31/2011 [corpo] art. 9 n.º 1 (vigor 2015-05-29). Caução = 250 € × seats, never below 50 000 €. -/
def caucao (lugares : Nat) : Cents := max (caucaoPorLugar * lugares) caucaoMinima

/-- The floor binds exactly for halls of at most 200 seats. -/
theorem caucao_floor_iff (n : Nat) : caucao n = caucaoMinima ↔ n ≤ 200 := by
  unfold caucao caucaoPorLugar caucaoMinima
  unfold Cents
  rw [Int.max_def]
  split <;> constructor <;> intro h <;> omega

theorem caucao_mono (a b : Nat) (h : a ≤ b) : caucao a ≤ caucao b := by
  unfold caucao caucaoPorLugar caucaoMinima
  unfold Cents
  rw [Int.max_def, Int.max_def]
  split <;> split <;> omega

inductive FormaCaucao | deposito | garantiaBancariaAutonoma
  deriving DecidableEq, Repr

/-- Source: DL 31/2011 [corpo] art. 9 n.º 2 (vigor 2015-05-29). Admissible caução: bank deposit to the order of
Turismo de Portugal, or an autonomous bank guarantee that is `idonea` and mobilizable like a deposit; both follow the
SRIJ models. -/
def caucaoFormaValida (f : FormaCaucao) (segueModeloSRIJ idonea mobilizavel : Bool) : Bool :=
  segueModeloSRIJ && match f with
    | .deposito => true
    | .garantiaBancariaAutonoma => idonea && mobilizavel

/-- Source: DL 31/2011 [corpo] art. 9 n.º 3 (vigor 2015-05-29). Reinforcement due when the caução was used or is
insufficient; period of 30 days from the SRIJ notification. -/
def reforcoDevido (utilizada insuficiente : Bool) : Bool := utilizada || insuficiente

/-- Source: DL 31/2011 [corpo] art. 9 n.º 3 (vigor 2015-05-29). Last day to reinforce: notification + 30 days. -/
def reforcoPrazo (notificacao : Date) : Date := notificacao.addDays 30

/-- Source: DL 31/2011 [corpo] art. 9 n.º 4 (vigor 2015-05-29). Failure to reinforce in time: SRIJ may apply
penalties and the grantor may terminate the concession. `reforco = none` means never reinforced. -/
def faltaReforco (utilizada insuficiente : Bool) (notificacao : Date) (reforco : Option Date) : Bool :=
  reforcoDevido utilizada insuficiente &&
    match reforco with
    | none => true
    | some d => decide (reforcoPrazo notificacao < d)

/-! ## Art. 12 — other activities -/

inductive Atividade | restauracao | animacao | maquinasDiversao
  deriving DecidableEq, Repr

/-- Source: DL 31/2011 [corpo] art. 12 n.º 3 (vigor 2015-05-29). At most 10 amusement machines in the support areas. -/
def maxMaquinas : Nat := 10

/-- Source: DL 31/2011 [corpo] art. 12 n.ºs 1-5 (vigor 2015-05-29). An ancillary activity is lawful iff it is
prior-authorized by SRIJ, does not compromise bingo as main activity, and (machines) the count is ≤ 10. -/
def atividadePermitida (a : Atividade) (autorizada comprometeBingo : Bool) (nMaquinas : Nat) : Bool :=
  autorizada && !comprometeBingo &&
    match a with
    | .maquinasDiversao => decide (nMaquinas ≤ maxMaquinas)
    | _ => true

/-- Source: DL 31/2011 [corpo] art. 12 n.º 6 (vigor 2015-05-29). Decision on the authorization within 15 days. -/
def decisaoPrazo (pedido : Date) : Date := pedido.addDays 15

/-- Source: DL 31/2011 [corpo] art. 12 n.º 7 (vigor 2015-05-29). Cession of an ancillary activity only with prior
SRIJ authorization. -/
def cessaoPermitida (previamenteAutorizada : Bool) : Bool := previamenteAutorizada

/-! ## Art. 14 — opening periods and hours -/

/-- Source: DL 31/2011 [corpo] art. 14 n.º 1 (vigor 2015-05-29). Temporary closure authorized by the comissão de
jogos, on a reasoned request, respecting labour law, up to 6 accumulated months per year. -/
def encerramentoTemporarioOk (fundamentado respeitaLaboral autorizado : Bool)
    (mesesJaNoAno mesesPedidos : Nat) : Bool :=
  fundamentado && respeitaLaboral && autorizado && decide (mesesJaNoAno + mesesPedidos ≤ 6)

/-- Source: DL 31/2011 [corpo] art. 14 n.ºs 2, 4 (vigor 2015-05-29). Maximum daily opening hours: 12, or 12 + 3 for the
separate electronic-bingo division. -/
def maxHorasDia (divisaoEletronico : Bool) : Nat := if divisaoEletronico then 12 + 3 else 12

/-- Source: DL 31/2011 [corpo] art. 14 n.ºs 2, 5 (vigor 2015-05-29). The schedule is communicated electronically to
SRIJ at least 8 days before it applies (also for the extended electronic schedule). -/
def horarioComunicadoOk (comunicacao inicio : Date) : Bool := decide (comunicacao.addDays 8 ≤ inicio)

/-- Source: DL 31/2011 [corpo] art. 14 n.º 3 (vigor 2015-05-29). Closing announced between plays, never less than
10 minutes before the end of the schedule. -/
def anuncioEncerramentoOk (entreJogadas : Bool) (minutosAntes : Nat) : Bool :=
  entreJogadas && decide (10 ≤ minutosAntes)

theorem horas_eletronico_extra : maxHorasDia true - maxHorasDia false = 3 := rfl

/-! ## Art. 15 — access -/

/-- Source: DL 31/2011 [corpo] art. 15 n.º 1 (vigor 2015-05-29). Minimum age to enter: 18. -/
def idadeMinima : Nat := 18

/-- Source: DL 31/2011 [corpo] art. 15 n.ºs 1, 3 (vigor 2015-05-29). Access is allowed only to persons aged 18 or more
whose presence is not inconvenient or disturbing (the concessionaire must refuse the others). -/
def acessoPermitido (idade : Nat) (inconveniente : Bool) : Bool :=
  decide (idadeMinima ≤ idade) && !inconveniente

/-- Source: DL 31/2011 [corpo] art. 15 n.º 1 (vigor 2015-05-29). ID must be requested at the entrance when there is
doubt about age. -/
def deveSolicitarId (duvidaIdade : Bool) : Bool := duvidaIdade

/-! ## Art. 16 — stay in the halls -/

/-- Source: DL 31/2011 [corpo] art. 16 n.ºs 1-2 (vigor 1900-01-01). Persons banned under art. 32, or found in breach of
the law, may not stay (they are ordered out). -/
def permanenciaPermitida (proibidoArt32 emInfracao : Bool) : Bool := !proibidoArt32 && !emInfracao

/-- Source: DL 31/2011 [corpo] art. 16 n.º 3 (vigor 1900-01-01). A removal by the hall manager is reported to the
inspection service within 24 hours. -/
def comunicacaoRetiradaOk (horasDepois : Nat) : Bool := decide (horasDepois ≤ 24)

/-- Source: DL 31/2011 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Confirmation of the removal implies a preventive ban
from the halls where the facts occurred. -/
def proibicaoPreventiva (confirmada : Bool) : Bool := confirmada

/-! ## Art. 19 — staff -/

/-- Source: DL 31/2011 [corpo] art. 19 n.º 1 (vigor 1900-01-01). The staff must include a chefe de sala. -/
def quadroPessoalOk (temChefeSala pessoalSuficiente : Bool) : Bool := temChefeSala && pessoalSuficiente

/-- Source: DL 31/2011 [corpo] art. 19 n.º 3 (vigor 1900-01-01). After notification, 15 days to correct a staffing
failure that harms the operation. -/
def correcaoPessoalPrazo (notificacao : Date) : Date := notificacao.addDays 15

/-- Source: DL 31/2011 [corpo] art. 19 n.º 4 (vigor 1900-01-01). The titles inspector / subinspector are forbidden. -/
def designacaoPermitida (inspectorOuSub : Bool) : Bool := !inspectorOuSub

/-! ## Art. 26 — inventory -/

/-- Source: DL 31/2011 [corpo] art. 26 (vigor 1900-01-01). Inventory updated every two years: next update year. -/
def proximaAtualizacao (ultima : Nat) : Nat := ultima + 2

/-- Source: DL 31/2011 [corpo] art. 26 (vigor 1900-01-01). Change maps drawn up from the end of the update year until
the end of the first semester of the following year. -/
def mapasJanela (anoAtualizacao : Nat) : Date × Date :=
  (⟨anoAtualizacao, 12, 31⟩, ⟨anoAtualizacao + 1, 6, 30⟩)

def mapasNoPrazo (anoAtualizacao : Nat) (d : Date) : Bool :=
  decide ((mapasJanela anoAtualizacao).1 ≤ d) && decide (d ≤ (mapasJanela anoAtualizacao).2)

/-! ## Arts. 27-29 — distribution of gross card revenue -/

inductive Local | foraCasino | casino
  deriving DecidableEq, Repr

inductive Modalidade | tradicional | eletronico
  deriving DecidableEq, Repr

def cem : Rate := 100000

/-- Source: DL 31/2011 [corpo] art. 27 n.ºs 1-2 (vigor 2015-05-29). Prize rate of gross card revenue: traditional
55 % outside casinos, 60 % in casinos; electronic at least 60 %. -/
def taxaPremiosMin : Local → Modalidade → Rate
  | .foraCasino, .tradicional => 55000
  | .casino, .tradicional => 60000
  | _, .eletronico => 60000

/-- Source: DL 31/2011 [corpo] art. 28 n.ºs 1-2 (vigor 2015-05-29). Concessionaire's base share: outside casinos 35 %
(traditional) / 32 % (electronic); in casinos everything not reserved for prizes. -/
def taxaConcessionarioBase : Local → Modalidade → Rate
  | .foraCasino, .tradicional => 35000
  | .foraCasino, .eletronico => 32000
  | .casino, m => cem - taxaPremiosMin .casino m

/-- Source: DL 31/2011 [corpo] art. 28 n.º 3 (vigor 2015-05-29). The concessionaire may raise the prize rate `p` above
the art. 27 rate only by cutting its own share (8 days' notice to SRIJ). Admissible iff min ≤ p and the cut does not
exceed the concessionaire's share. -/
def taxaPremiosAdmissivel (l : Local) (m : Modalidade) (p : Rate) : Prop :=
  taxaPremiosMin l m ≤ p ∧ p - taxaPremiosMin l m ≤ taxaConcessionarioBase l m

/-- Source: DL 31/2011 [corpo] art. 28 n.ºs 1-3 (vigor 2015-05-29). Concessionaire share after an art. 28 n.º 3
increase of the prize rate to `p`. -/
def taxaConcessionario (l : Local) (m : Modalidade) (p : Rate) : Rate :=
  taxaConcessionarioBase l m - (p - taxaPremiosMin l m)

/-- Source: DL 31/2011 [corpo] art. 29 n.º 1 (vigor 2015-05-29). Public residue: gross revenue not reserved for prizes
nor for the concessionaire. -/
def taxaPublica (l : Local) (m : Modalidade) (p : Rate) : Rate :=
  cem - p - taxaConcessionario l m p

/-- Outside casinos the public residue is 10 % (traditional) or 8 % (electronic), whatever prize rate the
concessionaire chooses under art. 28 n.º 3. -/
theorem public_share_invariant_fora (m : Modalidade) (p : Rate) :
    taxaPublica .foraCasino m p = (match m with | .tradicional => 10000 | .eletronico => 8000) := by
  cases m <;> simp only [taxaPublica, taxaConcessionario, taxaConcessionarioBase, taxaPremiosMin, cem] <;>
    unfold Rate at * <;> omega

/-- In casino halls the art. 29 residue is always zero. -/
theorem casino_public_share_zero (m : Modalidade) (p : Rate) : taxaPublica .casino m p = 0 := by
  cases m <;> simp only [taxaPublica, taxaConcessionario, taxaConcessionarioBase, taxaPremiosMin, cem] <;>
    unfold Rate at * <;> omega

/-- Outside casinos the electronic prize rate can go up to 92 % (the concessionaire's whole 32 %). -/
theorem eletronico_fora_max (p : Rate) :
    taxaPremiosAdmissivel .foraCasino .eletronico p ↔ 60000 ≤ p ∧ p ≤ 92000 := by
  simp only [taxaPremiosAdmissivel, taxaPremiosMin, taxaConcessionarioBase]; unfold Rate at *; omega

/-- Alternative reading for electronic bingo: prize rate `p ≥ 60 %` set directly under art. 27 n.º 2 while the
concessionaire keeps its fixed 32 %; the residue then shrinks. The two readings differ for every `p > 60 %`. -/
def taxaPublicaLeituraFixa (p : Rate) : Rate := cem - p - 32000

theorem electronic_readings_differ (p : Rate) (h : 60000 < p) :
    taxaPublicaLeituraFixa p < taxaPublica .foraCasino .eletronico p := by
  have := public_share_invariant_fora .eletronico p
  simp only at this; rw [this]; unfold taxaPublicaLeituraFixa cem; unfold Rate at *; omega

/-- Source: DL 31/2011 [corpo] art. 27 n.º 3 (vigor 2015-05-29). When electronic bingo is played simultaneously in more
than one hall, at least 30 % of the prize percentage goes to each hall's own prizes (reading A: 30 % of the prize
percentage `p`; `loc` is the local-prize rate of revenue). -/
def localPrizeOk (salas : Nat) (p loc : Rate) : Prop :=
  salas ≤ 1 ∨ p * 30 ≤ loc * 100

/-- Reading B: 30 percentage points of revenue. -/
def localPrizeOkB (salas : Nat) (loc : Rate) : Prop := salas ≤ 1 ∨ 30000 ≤ loc

/-- At the 60 % floor, reading A asks for 18 points, reading B for 30: a local rate in [18 %, 30 %) separates them. -/
theorem local_prize_readings_differ :
    localPrizeOk 2 60000 18000 ∧ ¬ localPrizeOkB 2 18000 := by
  unfold localPrizeOk localPrizeOkB; unfold Rate; omega

/-- Source: DL 31/2011 [corpo] art. 29 n.º 1 (vigor 2015-05-29). Consignment of the public residue: non-club
concessionaires 10 % IPDJ / 45 % regional tourism entity / 45 % Turismo de Portugal; sports clubs 75 % IPDJ / 25 %
Turismo de Portugal. Returns (IPDJ, ERT, Turismo de Portugal). -/
def consignacao (clubeDesportivo : Bool) : Rate × Rate × Rate :=
  if clubeDesportivo then (75000, 0, 25000) else (10000, 45000, 45000)

theorem consignacao_total (c : Bool) :
    (consignacao c).1 + (consignacao c).2.1 + (consignacao c).2.2 = cem := by
  cases c <;> rfl

/-- IPDJ's amount (units of 10⁻⁵ cent × 10⁵) from gross card revenue `g`. -/
def ipdjMontante (l : Local) (m : Modalidade) (p : Rate) (clube : Bool) (g : Cents) : Int :=
  scaled (scaled g (taxaPublica l m p)) (consignacao clube).1

/-- Outside casinos, traditional bingo of a sports club: IPDJ gets 7,5 % of gross revenue (75 % of 10 %). -/
theorem ipdj_clube_tradicional (p g : Int) :
    ipdjMontante .foraCasino .tradicional p true g = scaled g 7500 * 100000 := by
  have h := public_share_invariant_fora .tradicional p
  simp only at h
  simp only [ipdjMontante, h, consignacao, scaled, ite_true]
  rw [Int.mul_assoc, Int.mul_assoc]; rfl

/-! ## Art. 30 — monthly deposit -/

/-- Source: DL 31/2011 [corpo] art. 30 n.º 2 (vigor 2015-05-29). Amounts of month `m` of year `y` are deposited by day
10 of the following month. -/
def depositoPrazo (y m : Nat) : Date := if m = 12 then ⟨y + 1, 1, 10⟩ else ⟨y, m + 1, 10⟩

example : depositoPrazo 2026 12 = ⟨2027, 1, 10⟩ := rfl

/-! ## Art. 32 — access bans -/

/-- Source: DL 31/2011 [corpo] art. 32 n.º 1 (vigor 2015-05-29). Maximum ban: two years (24 months). -/
def proibicaoMaxMeses : Nat := 24

/-- Source: DL 31/2011 [corpo] art. 32 n.º 2 (vigor 2015-05-29). Preventive ban: at most one year, and only on
sufficient indications of inconvenience. -/
def proibicaoPreventivaMaxMeses : Nat := 12

/-- Source: DL 31/2011 [corpo] art. 32 n.ºs 1-2 (vigor 2015-05-29). Validity of a ban of `meses` months. -/
def proibicaoValida (meses : Nat) (preventiva indiciosSuficientes : Bool) : Bool :=
  if preventiva then indiciosSuficientes && decide (meses ≤ proibicaoPreventivaMaxMeses)
  else decide (meses ≤ proibicaoMaxMeses)

/-! ## Art. 36 — SRIJ powers -/

/-- Source: DL 31/2011 [corpo] art. 36 n.º 1 (vigor 2015-05-29). An unlicensed operator must stop within at most 48 hours
of the notification (hours counted from notification). -/
def cessacaoNoPrazo (horasAteCessar : Nat) : Bool := decide (horasAteCessar ≤ 48)

/-- Source: DL 31/2011 [corpo] art. 36 n.º 4 (vigor 2015-05-29). Traditional cards are delivered only after requisition
and payment of the price fixed by the comissão de jogos. -/
def entregaCartoes (requisitados pagos : Bool) : Bool := requisitados && pagos

/-! ## Arts. 37, 39 — administrative fines of concessionaires -/

inductive Gravidade | leve | grave | muitoGrave
  deriving DecidableEq, Repr

inductive Culpa | dolo | negligencia | semCulpa
  deriving DecidableEq, Repr

/-- Source: DL 31/2011 [corpo] art. 39 n.º 1 (vigor 1900-01-01). Fine bounds (cents): leve 250-2 000 €, grave
2 500-5 000 €, muito grave 5 500-20 000 €. -/
def multaLimites : Gravidade → Cents × Cents
  | .leve => (25000, 200000)
  | .grave => (250000, 500000)
  | .muitoGrave => (550000, 2000000)

/-- Source: DL 31/2011 [corpo] art. 37 n.ºs 1, 7, 8 (vigor 1900-01-01). Liability even without fault; bounds reduced to
two thirds for mere negligence and to one half without fault (exact, by cross-multiplication). -/
def multaValida (g : Gravidade) (c : Culpa) (m : Cents) : Prop :=
  let (lo, hi) := multaLimites g
  match c with
  | .dolo => lo ≤ m ∧ m ≤ hi
  | .negligencia => 2 * lo ≤ 3 * m ∧ 3 * m ≤ 2 * hi
  | .semCulpa => lo ≤ 2 * m ∧ 2 * m ≤ hi

instance (g : Gravidade) (c : Culpa) (m : Cents) : Decidable (multaValida g c m) := by
  unfold multaValida; cases g <;> cases c <;> exact inferInstance

/-- A no-fault muito grave fine can be as low as 2 750 € (half of 5 500 €), and not lower. -/
theorem semCulpa_muitoGrave_min : multaValida .muitoGrave .semCulpa 275000 ∧
    ¬ multaValida .muitoGrave .semCulpa 274999 := by decide

/-- The ceilings are ordered by culpability: a no-fault fine stays under the negligence ceiling (2/3), and a
negligent fine under the doloso ceiling. -/
theorem multa_tetos_ordenados (g : Gravidade) (m : Cents) :
    (multaValida g .semCulpa m → 3 * m ≤ 2 * (multaLimites g).2) ∧
    (multaValida g .negligencia m → m ≤ (multaLimites g).2) := by
  cases g <;> simp only [multaValida, multaLimites] <;> unfold Cents at * <;> omega

/-- Source: DL 31/2011 [corpo] art. 37 n.ºs 4-5 (vigor 1900-01-01). Executive officers answer subsidiarily for fines on
facts of their term, unless they prove neither the infraction nor the shortfall of assets is imputable to them. -/
def administradorResponde (factosNoMandato concessionarioSemBens provaNaoImputavel : Bool) : Bool :=
  factosNoMandato && concessionarioSemBens && !provaNaoImputavel

/-- Source: DL 31/2011 [corpo] art. 37 n.º 6 (vigor 1900-01-01). The concessionaire answers subsidiarily for coimas
imposed on its employees under art. 41. -/
def concessionarioRespondeCoimaEmpregado (empregadoNaoPagou : Bool) : Bool := empregadoNaoPagou

/-- Calendar months added with the day clamped to the month's end. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 31/2011 [corpo] art. 39 n.º 6 (vigor 1900-01-01). Accessory closure of 8 days to 6 months, only for
muito grave infractions, on proposal of the comissão de jogos. -/
def encerramentoSancaoOk (g : Gravidade) (propostaComissao : Bool) (inicio fim : Date) : Bool :=
  g == .muitoGrave && propostaComissao &&
    decide (inicio.addDays 8 ≤ fim) && decide (fim ≤ addMonths inicio 6)

theorem encerramento_so_muito_grave (g : Gravidade) (p : Bool) (a b : Date)
    (h : encerramentoSancaoOk g p a b = true) : g = .muitoGrave := by
  cases g <;> simp_all [encerramentoSancaoOk]

/-! ## Arts. 41-43, 45 — contra-ordenações -/

inductive InfracaoEmpregado
  | jogar | fraude | emprestimos | vendaAcimaPreco | retencaoInjustificada | comissaoGratificacoes
  | violacaoArt20 | solicitarGratificacoes | acessoContraArt15 | participacaoPremios | sigiloArt23
  deriving DecidableEq, Repr

/-- Source: DL 31/2011 [corpo] art. 41 n.ºs 1-2 (vigor 2015-05-29). Employees: coima 200-3 000 € for each listed
infraction; negligence and attempt punishable. -/
def coimaEmpregado (_ : InfracaoEmpregado) : Cents × Cents := (20000, 300000)

inductive InfracaoFrequentador
  | falsificacaoCartoes          -- n.º 1
  | recusaIdentificacao | perturbacao | faltaColaboracao | entradaProibida  -- n.º 2
  | menorOuSemDocumento          -- n.º 3
  deriving DecidableEq, Repr

/-- Source: DL 31/2011 [corpo] art. 42 n.ºs 1-3 (vigor 2015-05-29). Patrons: 500-3 740 € (forged cards), 200-2 500 €
(n.º 2), 30-200 € (minors or persons without ID). -/
def coimaFrequentador : InfracaoFrequentador → Cents × Cents
  | .falsificacaoCartoes => (50000, 374000)
  | .menorOuSemDocumento => (3000, 20000)
  | _ => (20000, 250000)

/-- Source: DL 31/2011 [corpo] art. 42 n.º 4 (vigor 2015-05-29). Reincidence in an infraction of the same nature within
one year (calendar year from the previous infraction) is an aggravating circumstance. -/
def agravanteReincidencia (mesmaNatureza : Bool) (anterior atual : Date) : Bool :=
  mesmaNatureza && decide (atual ≤ addMonths anterior 12)

/-- Source: DL 31/2011 [corpo] art. 43 n.º 1 (vigor 1900-01-01). Accessory professional ban for art. 41 offences: up to
90 days. -/
def interdicaoProfissaoMaxDias : Nat := 90

/-- Source: DL 31/2011 [corpo] art. 43 n.º 2 (vigor 1900-01-01). Accessory entry ban for art. 42 offences: up to two
years (n.º 1), one year (n.º 2); none provided for n.º 3. In months. -/
def proibicaoEntradaMaxMeses : InfracaoFrequentador → Option Nat
  | .falsificacaoCartoes => some 24
  | .menorOuSemDocumento => none
  | _ => some 12

/-- The art. 43 n.º 2 accessory bans never exceed art. 32's general two-year limit. -/
theorem accessory_ban_matches_art32 (i : InfracaoFrequentador) (k : Nat)
    (h : proibicaoEntradaMaxMeses i = some k) : k ≤ proibicaoMaxMeses := by
  cases i <;> simp [proibicaoEntradaMaxMeses] at h <;> subst h <;> decide

/-- The employee who lets a minor in (art. 41 i)) faces at least 200 €, the minor's own maximum (art. 42 n.º 3). -/
theorem employee_min_eq_patron_minor_max :
    (coimaEmpregado .acessoContraArt15).1 = (coimaFrequentador .menorOuSemDocumento).2 := rfl

/-- Source: DL 31/2011 [corpo] art. 45 (vigor 1900-01-01). Coimas: 60 % to the State, 40 % to Turismo de Portugal
(returns (Estado, Turismo de Portugal) rates). -/
def destinoCoimas : Rate × Rate := (60000, 40000)

theorem destinoCoimas_total : destinoCoimas.1 + destinoCoimas.2 = cem := rfl

end Law.Acts.DL_31_2011.P007
