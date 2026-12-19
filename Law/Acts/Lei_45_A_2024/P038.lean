import Law.Common

/-!
# Lei 45-A/2024 (Orçamento do Estado para 2025), batch 038: arts. 16 to 76

## Articles formalized
art. 16 (service-acquisition charges: 2,75 % growth cap of n.os 1 and 2, prior authorization of n.º 3 and its
compensation, the dispensation of n.º 4 and its delegation, scope n.º 5, exclusions n.os 6 to 9 with their different
reach, who authorizes in n.os 10 and 11, nullity n.º 15), 18 (tarefa and avença: binding prior parecer, its two
conditions, who issues it, exemptions n.os 5 and 6, the 30-day communication and 2024 cap of n.º 7, tacit approval
after 15 working days, nullity), 19 (extraordinary price update: eligible services, date test, RMMG conditions,
"estritamente necessário" ceiling, portaria within 10 days, competence for local entities), 20 (consultative bodies:
the three grounds for extinction, inactivity over six months, report by end of the first half of 2026), 21 (mobility
extension to 2025-12-31, favourable parecer for cedência and who gives it), 33 (higher-education hiring: 5 % of 2024
payroll, parecer dispensed up to 3 %, n.º 2 additions, n.º 3 exclusions now including FCT-Tenure, exceptional
parecer), 37 (retired doctors: pension plus 75 % of pay, proportional to hours, monthly average, effects from
2025-02-01), 38 (at least 400 pre-hospital technicians), 46 (water/sanitation workers: transition requirements, one
year of contract, fixed-term window, extension until the competition ends), 49 (rail retirees: pension plus up to
75 % of pay), 50 (security forces: the four admissible grounds for reserve/pre-retirement, 36 years of service and
55 years of age, annual contingent), 53 (2 % cap on growth of public-company debt), 55 (aggravation of arrears and
its consequences, 10 / 60 / 20-day periods), 65 (annulment of social-security credits: 20 years, or under 50 € and
10 years), 66 (transfers to FEFSS, 50 000 000 € FNRE cap, onerosidade until a lease, bonificação conditions), 68
(own-revenue amounts), 69 (data exchange deadlines: end of February, 60 days, end of the second following month),
70 (VAT transfer of 1 138 218 797 €), 72 (Pego workers: which payments, base at cessation, Fundo Ambiental), 76
(lending limits: 6 000 000 000 € plus 2025 repayments, 2 035 000 000 € for SFA, State-aid credit ranking, n.º 5
exclusion).

Triaged: art. 24 (organisational).

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`). Percentages of money are compared exactly by
  cross-multiplying by `cem` = 100 %; the statute never says how to round. Art. 37 n.º 2 proportion is floored.
* Authorizations, pareceres, "situações excecionais", "necessários", "comprovadamente" are `Bool` inputs.
* Entry into force (1 January 2025) is read from art. 335 and defined locally.
* Art. 16: the amounts fed to `cumpreN1` / `cumpreN2` are those of contracts not exempt (n.º 7 removes co-financed
  contracts from n.º 1 only; n.º 8 removes its alíneas from n.º 2 only; n.os 6 and 9 remove n.os 1 to 3). The n.º 4
  dispensation covers n.os 1 and 2 and "n.º 3 in fine" (the compensation), not the n.º 3 authorization itself.
  N.º 2 "o montante pago em 2024" is read as the amount paid in 2024 under the contracts with identical object.
* Art. 18 n.º 8: "15 dias úteis" is counted by the caller (`diasUteisDecorridos`); n.º 7 "30 dias" uses calendar days
  (`Date.addDays`), the article not saying otherwise. Same for art. 55 (10 / 60 / 20 days, as day offsets).
* Art. 19 n.º 1 date test "celebrados em data anterior a 1 de janeiro de 2025 ou ... as propostas ... apresentadas em
  data anterior": given that a proposal precedes the contract, this is just "proposal before 2025-01-01"
  (`data19_reduz_a_proposta`).
* Art. 46 n.º 1 "celebrado há, pelo menos, um ano": anniversary date by adding one to the year.
* Art. 50 n.º 1 b): both 36 years of service and 55 of age, plus the statutory conditions (`Bool`).
* Art. 66 n.º 1: a negative annual balance of the previdencial system transfers nothing (`max 0`).
* Art. 69 n.º 3 "até ao final do segundo mês seguinte a essa alteração": last day of the month two after the month of
  the alteration.

## Year-on-year comparisons (values of Lei 82/2023, read from the DB, defined locally)
* Art. 16 vs Lei 82/2023 art. 42: cap goes from 2 % to 2,75 % (`teto2025_mais_largo`).
* Art. 33 vs Lei 82/2023 art. 22 n.º 3: FCT-Tenure indefinite hiring newly excluded from the 5 % cap
  (`fctTenure_nova_exclusao`).
* Art. 70 vs Lei 82/2023 art. 87: +53 167 513 € (`iva_aumento`). Art. 76 vs Lei 82/2023 art. 99: n.º 1 limit
  +1 000 000 000 €, n.º 2 unchanged (`emprestimos_aumento`). Art. 53 keeps the 2 % of Lei 82/2023 art. 38.

## Notes (not findings)
* Art. 19 n.os 2 and 3 now point to "artigo 16.º" (this law's service-acquisition article) where Lei 82/2023 art. 45
  pointed to art. 64 of Lei 2/2020 (the 2020 version of the same article). Art. 16 n.º 6 g) excludes autarquias locais
  and entidades intermunicipais from n.os 1 to 3, so for them the n.º 3 competence never engages
  (`art19_n3_sem_objeto_autarquias`). Not a finding: Lei 73/2013 art. 2 also lists other entities (entidades
  associativas municipais, empresas locais, serviços e fundos autónomos do setor local) for which it still works.
* Art. 16: a co-financed contract (n.º 7) escapes n.º 1 but stays under n.º 2 (`n7_so_afasta_n1`); deliberate.
* Art. 18 n.º 7 caps f) contracts at the 2024 amount (no growth), stricter than art. 16's 2,75 %
  (`n7_mais_estrito_que_art16`); different articles, different object, not a conflict.
* Art. 21 n.º 2 has no lower bound on when the mobility ended, as in the 2024 text.
* Art. 55 n.º 1 adds additional budget appropriations to the arrears balance, so an entity whose arrears fell can be
  in "agravamento" (`agravamento_com_atrasos_a_descer`); this is the stated definition, not an error.
* Art. 49 "até 75 %" vs art. 37 a fixed 75 %: the rail maximum equals the doctors' full-time amount.

## Findings
None.

## Left out
Art. 16 n.os 12 to 14 (Assembleia da República, other consultations, inapplicability of other rules); art. 18 n.º 3;
art. 19 n.º 2 content of the portaria; art. 20 n.º 1; art. 21 n.º 5; art. 33 n.º 5; art. 37 n.os 5 to 11 (patient
lists, juntas médicas, despacho); art. 46 n.os 2, 3, 9; art. 50 n.º 3; art. 53 n.º 2; art. 69 n.os 1, 4 to 7; art. 76
n.º 3.
-/

namespace Law.Acts.Lei_45_A_2024.P038

open Law

/-- Number of cents in one euro. -/
def euro : Cents := 100

/-- 100 % in milli-percent. -/
def cem : Rate := 100000

/-- Source: Lei 45-A/2024 [decreto] art. 335 (vigor 1900-01-01). Entry into force of the 2025 budget law: 1 January 2025. -/
def entradaEmVigor : Date := ⟨2025, 1, 1⟩

/-- `x` is at most `base` increased by `r` (exact). -/
def ateAcrescido (x base : Cents) (r : Rate) : Bool := decide (x * cem ≤ base * (cem + r))

/-! ## Art. 16 — Encargos com contratos de aquisição de serviços -/

/-- Source: Lei 45-A/2024 [decreto] art. 16 n.os 1, 2 (vigor 1900-01-01). Allowed growth over 2024: 2,75 %. -/
def acrescimo16 : Rate := 2750

/-- Source: Lei 82/2023 [decreto] art. 42 n.os 1, 2 (vigor 1900-01-01). The 2024 budget allowed 2 % over 2023. -/
def acrescimo2024 : Rate := 2000

/-- Facts about a contract / entity relevant to art. 16. -/
structure Contexto16 where
  /-- n.º 5 a) to d): the contracting entity is in scope -/
  entidadeAbrangida : Bool
  /-- n.º 6 a) to h): excluded from n.os 1 to 3 -/
  excecaoN6 : Bool := false
  /-- n.º 6 g): autarquia local or entidade intermunicipal (a case of n.º 6) -/
  autarquiaOuIntermunicipal : Bool := false
  /-- n.º 9 a) to e): excluded from n.os 1 to 3 -/
  excecaoN9 : Bool := false
  /-- n.º 7: co-financed by European / international funds or MFEEE, or funded by transfers of EU origin -/
  cofinanciadoN7 : Bool := false
  /-- n.º 8 a) to d): excluded from n.º 2 -/
  excecaoN8 : Bool := false
  /-- n.º 4: exceptional dispensation granted -/
  dispensaN4 : Bool := false

/-- Source: Lei 45-A/2024 [decreto] art. 16 n.os 5, 6, 9 (vigor 1900-01-01). N.os 1 to 3 reach the contract
(in scope and not excluded by n.º 6, including g) autarquias, or n.º 9). -/
def alcancaN1a3 (c : Contexto16) : Bool :=
  c.entidadeAbrangida && !c.excecaoN6 && !c.autarquiaOuIntermunicipal && !c.excecaoN9

/-- Source: Lei 45-A/2024 [decreto] art. 16 n.os 1, 4, 7 (vigor 1900-01-01). The global cap of n.º 1 applies. -/
def aplicaN1 (c : Contexto16) : Bool := alcancaN1a3 c && !c.cofinanciadoN7 && !c.dispensaN4

/-- Source: Lei 45-A/2024 [decreto] art. 16 n.os 2, 4, 8 (vigor 1900-01-01). The identical-object cap of n.º 2 applies. -/
def aplicaN2 (c : Contexto16) : Bool := alcancaN1a3 c && !c.excecaoN8 && !c.dispensaN4

/-- Source: Lei 45-A/2024 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Global charges paid at most 2024 charges + 2,75 %. -/
def cumpreN1 (c : Contexto16) (pago2025 pago2024 : Cents) : Bool :=
  !aplicaN1 c || ateAcrescido pago2025 pago2024 acrescimo16

/-- Source: Lei 45-A/2024 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Charges and commitments of 2025 renewed or
concluded with identical object to a 2024 contract at most the amount paid in 2024 + 2,75 %. -/
def cumpreN2 (c : Contexto16) (encargos2025 pago2024 : Cents) : Bool :=
  !aplicaN2 c || ateAcrescido encargos2025 pago2024 acrescimo16

/-- Source: Lei 45-A/2024 [decreto] art. 16 n.º 3 (vigor 1900-01-01). A new contract with an object different from a
2024 contract needs prior authorization. -/
def exigeAutorizacaoN3 (c : Contexto16) (objetoDiferente : Bool) : Bool := alcancaN1a3 c && objetoDiferente

/-- Source: Lei 45-A/2024 [decreto] art. 16 n.os 3, 4 (vigor 1900-01-01). The request must indicate the compensation
for n.º 1, unless the n.º 4 dispensation ("n.º 3 in fine") was granted. -/
def exigeCompensacaoN3 (c : Contexto16) (objetoDiferente : Bool) : Bool :=
  exigeAutorizacaoN3 c objetoDiferente && !c.dispensaN4

/-- Where the authorizing entity sits. -/
inductive Ambito16 where
  | administracaoCentral
  | regiaoAutonomaOuSERegional
  | ensinoSuperior
  deriving DecidableEq, Repr

/-- Who issues the n.os 3 and 4 authorizations. -/
inductive Autorizante where
  | membroGovernoSetorial
  | orgaoExecutivo
  | reitorOuPresidente
  deriving DecidableEq, Repr

/-- Source: Lei 45-A/2024 [decreto] art. 16 n.os 3, 4, 10, 11 (vigor 1900-01-01). Authority for n.os 3 and 4. -/
def autorizante16 : Ambito16 → Autorizante
  | .administracaoCentral => .membroGovernoSetorial
  | .regiaoAutonomaOuSERegional => .orgaoExecutivo
  | .ensinoSuperior => .reitorOuPresidente

/-- Source: Lei 45-A/2024 [decreto] art. 16 n.os 3, 4 (vigor 1900-01-01). Delegation: the n.º 3 authorization may be
delegated; the n.º 4 dispensation only to another member of Government. -/
def delegacaoValida (dispensaN4 delegadoEMembroGoverno : Bool) : Bool :=
  !dispensaN4 || delegadoEMembroGoverno

/-- Source: Lei 45-A/2024 [decreto] art. 16 n.os 1 to 4, 15 (vigor 1900-01-01). The act is valid (otherwise null). -/
def valido16 (c : Contexto16) (objetoDiferente autorizado compensacaoIndicada : Bool)
    (pago2025 pago2024 encargosIdentico2025 pagoIdentico2024 : Cents) : Bool :=
  cumpreN1 c pago2025 pago2024 && cumpreN2 c encargosIdentico2025 pagoIdentico2024 &&
  (!exigeAutorizacaoN3 c objetoDiferente || autorizado) &&
  (!exigeCompensacaoN3 c objetoDiferente || compensacaoIndicada)

/-- 2024 cap for comparison (Lei 82/2023 art. 42 n.º 1). -/
def cumpreTeto2024 (pago pagoAnterior : Cents) : Bool := ateAcrescido pago pagoAnterior acrescimo2024

/-- The 2025 cap is strictly wider: every amount within 2 % is within 2,75 %, and 102,75 against 100 is not within 2 %. -/
theorem teto2025_mais_largo :
    (∀ x b : Cents, 0 ≤ b → cumpreTeto2024 x b = true → ateAcrescido x b acrescimo16 = true) ∧
    cumpreTeto2024 10275 10000 = false ∧ ateAcrescido 10275 10000 acrescimo16 = true := by
  refine ⟨?_, by decide, by decide⟩
  intro x b hb h
  simp only [cumpreTeto2024, ateAcrescido, acrescimo2024, acrescimo16, cem, decide_eq_true_eq] at *
  unfold Cents at *; omega

/-- N.º 7 removes co-financed contracts from n.º 1 only: they stay under n.º 2. -/
theorem n7_so_afasta_n1 :
    ∃ c : Contexto16, aplicaN1 c = false ∧ aplicaN2 c = true :=
  ⟨{ entidadeAbrangida := true, cofinanciadoN7 := true }, by decide, by decide⟩

/-- The n.º 4 dispensation never removes the n.º 3 authorization itself, only the compensation. -/
theorem dispensa_nao_afasta_autorizacao (c : Contexto16) (o : Bool) (h : c.dispensaN4 = true) :
    exigeAutorizacaoN3 c o = (alcancaN1a3 c && o) ∧ exigeCompensacaoN3 c o = false := by
  simp [exigeAutorizacaoN3, exigeCompensacaoN3, h]

/-! ## Art. 18 — Tarefa e avença -/

/-- A tarefa / avença contract under art. 18. -/
structure Contrato18 where
  /-- organ or service within the scope of the LTFP -/
  orgaoLTFP : Bool
  /-- n.º 6: autarquia local or entidade intermunicipal -/
  autarquia : Bool := false
  /-- n.º 5 a) to e), g) -/
  excecaoN5 : Bool := false
  /-- n.º 5 f): continuous training of teachers co-financed by structural funds -/
  alineaF : Bool := false

/-- Source: Lei 45-A/2024 [decreto] art. 18 n.os 1, 5, 6 (vigor 1900-01-01). A binding prior parecer is required. -/
def exigeParecer18 (c : Contrato18) : Bool := c.orgaoLTFP && !c.autarquia && !c.excecaoN5 && !c.alineaF

/-- Source: Lei 45-A/2024 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The parecer depends on the non-subordinate
nature (with any public-employment bond inconvenient) and on a budget-cover declaration. -/
def condicoesParecer18 (naoSubordinado vinculoInconveniente cabimento : Bool) : Bool :=
  naoSubordinado && vinculoInconveniente && cabimento

/-- Who gives the parecer. -/
inductive EmissorParecer18 where
  | membrosGovernoAPFinancas
  | orgaosGovernoProprio
  deriving DecidableEq, Repr

/-- Source: Lei 45-A/2024 [decreto] art. 18 n.os 1, 4 (vigor 1900-01-01). Regional administration and higher
education: their own governing organs; otherwise the AP and finance ministers. -/
def emissorParecer18 (regionalOuEnsinoSuperior : Bool) : EmissorParecer18 :=
  if regionalOuEnsinoSuperior then .orgaosGovernoProprio else .membrosGovernoAPFinancas

/-- Source: Lei 45-A/2024 [decreto] art. 18 n.º 8 (vigor 1900-01-01). Tacit approval: no pronouncement within 15
working days from entry of the process at the DGAEP. -/
def deferidoTacitamente (diasUteisDecorridos : Nat) (houvePronuncia : Bool) : Bool :=
  !houvePronuncia && decide (15 ≤ diasUteisDecorridos)

/-- Source: Lei 45-A/2024 [decreto] art. 18 n.º 7 (vigor 1900-01-01). An f) contract must be communicated to the
finance minister within 30 days of signature and its charges may never exceed the global charges paid in 2024. -/
def cumpreN7_18 (assinatura comunicacao : Date) (encargos2025 encargos2024 : Cents) : Bool :=
  decide (comunicacao ≤ assinatura.addDays 30) && decide (encargos2025 ≤ encargos2024)

/-- Source: Lei 45-A/2024 [decreto] art. 18 n.os 1, 2, 7, 8, 9 (vigor 1900-01-01). The act is valid (otherwise null). -/
def valido18 (c : Contrato18) (parecerFavoravel : Bool) (diasUteis : Nat) (houvePronuncia : Bool)
    (assinatura comunicacao : Date) (encargos2025 encargos2024 : Cents) : Bool :=
  (!exigeParecer18 c || parecerFavoravel || deferidoTacitamente diasUteis houvePronuncia) &&
  (!c.alineaF || cumpreN7_18 assinatura comunicacao encargos2025 encargos2024)

/-- Art. 18 n.º 7 (no growth over 2024) is stricter than the 2,75 % of art. 16. -/
theorem n7_mais_estrito_que_art16 :
    (∀ x b : Cents, 0 ≤ b → x ≤ b → ateAcrescido x b acrescimo16 = true) ∧
    ateAcrescido 10001 10000 acrescimo16 = true ∧ ¬ ((10001 : Cents) ≤ 10000) := by
  refine ⟨?_, by decide, by decide⟩
  intro x b hb h
  simp only [ateAcrescido, acrescimo16, cem, decide_eq_true_eq]
  unfold Cents at *; omega

/-! ## Art. 19 — Atualização extraordinária do preço -/

/-- Services covered by art. 19. -/
inductive Servico19 where
  | limpeza | segurancaVigilancia | manutencao | refeitorios | outro
  deriving DecidableEq, Repr

/-- A contract for art. 19. -/
structure Contrato19 where
  servico : Servico19
  plurianual : Bool
  celebracao : Date
  apresentacaoProposta : Date
  /-- "comprovadamente": RMMG-indexed labour was decisive in the price -/
  maoDeObraRMMGDeterminante : Bool
  /-- impact of the decree-law updating the RMMG -/
  impactoRMMG : Bool

/-- Source: Lei 45-A/2024 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Cut-off date: 1 January 2025. -/
def corte19 : Date := ⟨2025, 1, 1⟩

/-- Source: Lei 45-A/2024 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Eligibility for the extraordinary update. -/
def elegivel19 (c : Contrato19) : Bool :=
  c.servico != .outro && c.plurianual &&
  (decide (c.celebracao < corte19) || decide (c.apresentacaoProposta < corte19)) &&
  c.maoDeObraRMMGDeterminante && c.impactoRMMG

/-- Source: Lei 45-A/2024 [decreto] art. 19 n.os 1, 2 (vigor 1900-01-01). The update is admissible if eligible,
authorized, and no more than strictly necessary to restore the value of the contracted services. -/
def atualizacaoAdmissivel (c : Contrato19) (autorizada : Bool) (atualizacao necessario : Cents) : Bool :=
  elegivel19 c && autorizada && decide (atualizacao ≤ necessario)

/-- Source: Lei 45-A/2024 [decreto] art. 19 n.º 2 (vigor 1900-01-01). The portaria is due within 10 days of entry
into force. -/
def prazoPortaria19 : Date := entradaEmVigor.addDays 10

/-- Source: Lei 45-A/2024 [decreto] art. 19 n.º 3 (vigor 1900-01-01). For contracts with entities of Lei 73/2013
art. 2, the art. 16 authorization (when required) belongs to the executive organ or its president according to the
contract value (DL 197/99 art. 18, a parameter `presidentePeloValor`). -/
def competencia19 (entidadeLei73 exigeAutorizacao16 presidentePeloValor : Bool) : Option String :=
  if entidadeLei73 && exigeAutorizacao16 then
    some (if presidentePeloValor then "presidente do órgão executivo" else "órgão executivo")
  else none

theorem prazoPortaria19_val : prazoPortaria19 = ⟨2025, 1, 11⟩ := by decide +kernel

/-- As a proposal precedes the contract, the date test is just "proposal before 2025-01-01". -/
theorem data19_reduz_a_proposta (c p : Date) (h : p.key ≤ c.key) :
    (decide (c < corte19) || decide (p < corte19)) = decide (p < corte19) := by
  have e1 : decide (c < corte19) = decide (c.key < corte19.key) := rfl
  have e2 : decide (p < corte19) = decide (p.key < corte19.key) := rfl
  have e3 : corte19.key = 20250101 := rfl
  rw [e1, e2, e3]
  by_cases h1 : p.key < 20250101 <;> by_cases h2 : c.key < 20250101 <;> simp [h1, h2] <;> omega

/-- For autarquias and entidades intermunicipais the art. 16 authorization never arises (n.º 6 g)), so art. 19
n.º 3 gives them no competence. -/
theorem art19_n3_sem_objeto_autarquias (c : Contexto16) (o pres : Bool) (h : c.autarquiaOuIntermunicipal = true) :
    competencia19 true (exigeAutorizacaoN3 c o) pres = none := by
  simp [competencia19, exigeAutorizacaoN3, alcancaN1a3, h]

/-! ## Art. 20 — Administração consultiva -/

/-- A consultative body. -/
structure Organismo20 where
  duplicacaoCompetencias : Bool
  mesesInatividade : Nat
  sobreposicaoCES : Bool

/-- Source: Lei 45-A/2024 [decreto] art. 20 n.º 2 (vigor 1900-01-01). The Government extinguishes, merges or
incorporates the body: duplication, inactivity for more than six months, or overlap with the CES. -/
def deveSerReestruturado (o : Organismo20) : Bool :=
  o.duplicacaoCompetencias || decide (6 < o.mesesInatividade) || o.sobreposicaoCES

/-- Source: Lei 45-A/2024 [decreto] art. 20 n.º 2 c) (vigor 1900-01-01). Overlapping consultative functions are sent to the CES. -/
def remeteAoCES (o : Organismo20) : Bool := o.sobreposicaoCES

/-- Source: Lei 45-A/2024 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Progress reported to the Assembleia by the end
of the first half of 2026. -/
def prazoReporte20 : Date := ⟨2026, 6, 30⟩

/-- Exactly six months of inactivity is not enough ("superior a seis meses"). -/
theorem seis_meses_nao_basta :
    deveSerReestruturado ⟨false, 6, false⟩ = false ∧ deveSerReestruturado ⟨false, 7, false⟩ = true := by decide

/-! ## Art. 21 — Mobilidade -/

/-- Source: Lei 45-A/2024 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Latest date of the exceptional extension. -/
def prorrogacaoAte21 : Date := ⟨2025, 12, 31⟩

/-- Source: Lei 45-A/2024 [decreto] art. 21 n.os 3, 4 (vigor 1900-01-01). Who gives the cedência parecer: the
tutelary member of Government, or in local government the president of the executive organ / intermunicipal council
/ metropolitan executive committee. -/
def emissorParecer21 (administracaoLocal : Bool) : String :=
  if administracaoLocal then "presidente do órgão executivo / conselho intermunicipal / comissão executiva metropolitana"
  else "membro do Governo com poderes de direção, superintendência ou tutela"

/-- Source: Lei 45-A/2024 [decreto] art. 21 n.os 1 to 3 (vigor 1900-01-01). A mobility may be extended to
2025-12-31 by agreement: existing at entry into force with its maximum limit in 2025, or with its term reached by
entry into force; a cedência de interesse público also needs a favourable parecer. -/
def prorrogavel21 (limite : Date) (existenteAEntradaEmVigor acordo cedencia parecerFavoravel : Bool) : Bool :=
  acordo &&
  ((existenteAEntradaEmVigor && limite.y == 2025) || decide (limite ≤ entradaEmVigor)) &&
  (!cedencia || parecerFavoravel)

/-! ## Art. 33 — Ensino superior -/

/-- Source: Lei 45-A/2024 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Hiring cap: 5 % of 2024 staff expenditure. -/
def limite33 : Rate := 5000
/-- Source: Lei 45-A/2024 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Parecer dispensed if staff expenditure grows at most 3 %. -/
def limiarDispensa33 : Rate := 3000

/-- A hiring for art. 33. -/
structure Contratacao33 where
  /-- n.º 3: fixed-term teacher/researcher for programmes, projects, services -/
  aTermoProjetos : Bool := false
  /-- n.º 3: indefinite teacher/researcher under FCT-Tenure -/
  fctTenure : Bool := false
  /-- charges borne only by FCT transfers, own revenue or European funds for those programmes -/
  receitasElegiveis : Bool := false

/-- Source: Lei 45-A/2024 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Hiring excluded from n.º 1. -/
def excluida33 (c : Contratacao33) : Bool := (c.aTermoProjetos || c.fctTenure) && c.receitasElegiveis

/-- Source: Lei 82/2023 [decreto] art. 22 n.º 3 (vigor 1900-01-01). 2024 exclusion: fixed-term only. -/
def excluida2024 (c : Contratacao33) : Bool := c.aTermoProjetos && c.receitasElegiveis

/-- Source: Lei 45-A/2024 [decreto] art. 33 n.os 1, 2 (vigor 1900-01-01). Cap (10⁻⁵ cent): 5 % of 2024 payroll plus
the PREVPAP and DL 45/2016, 57/2016 charges increase. -/
def limiteContratacao33 (despesa2024 acrescimoN2 : Cents) : Int :=
  scaled despesa2024 limite33 + scaled acrescimoN2 cem

/-- Source: Lei 45-A/2024 [decreto] art. 33 n.os 1, 3, 4 (vigor 1900-01-01). The hiring is allowed: excluded by
n.º 3, or within the cap with the parecer dispensed (increase ≤ 3 %) or given, or by exceptional parecer. -/
def permitida33 (c : Contratacao33) (encargosNovos despesa2024 acrescimoN2 despesa2025 : Cents)
    (parecerN1 parecerExcecionalN4 : Bool) : Bool :=
  excluida33 c ||
  (decide (encargosNovos * cem ≤ limiteContratacao33 despesa2024 acrescimoN2) &&
    (ateAcrescido despesa2025 despesa2024 limiarDispensa33 || parecerN1)) ||
  parecerExcecionalN4

/-- FCT-Tenure indefinite hiring on eligible revenue is newly excluded from the cap in 2025. -/
theorem fctTenure_nova_exclusao :
    excluida33 { fctTenure := true, receitasElegiveis := true } = true ∧
    excluida2024 { fctTenure := true, receitasElegiveis := true } = false := by decide

/-! ## Art. 37 — Médicos aposentados; art. 49 — ferroviário -/

/-- Source: Lei 45-A/2024 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Share of the pay at retirement: 75 %. -/
def parcela37 : Rate := 75000

/-- Source: Lei 45-A/2024 [decreto] art. 37 n.os 1, 2 (vigor 1900-01-01). Monthly amount (10⁻⁵ cent): pension plus
75 % of the pay, scaled by contracted / regime weekly hours when fewer (floored). -/
def remuneracaoMedico (pensao remuneracao : Cents) (horasContratadas horasRegime : Nat) : Int :=
  scaled pensao cem +
    (if horasContratadas < horasRegime then
      scaled remuneracao parcela37 * horasContratadas / horasRegime
    else scaled remuneracao parcela37)

/-- Source: Lei 45-A/2024 [decreto] art. 37 n.º 3 (vigor 1900-01-01). Uneven weeks: average over a one-month
reference period (floored). -/
def mediaSemanal (horas : List Nat) : Nat := horas.foldl (· + ·) 0 / horas.length

/-- Source: Lei 45-A/2024 [decreto] art. 37 n.º 4 (vigor 1900-01-01). Effects from the first day of the month after
entry into force (ongoing situations, upon declaration). -/
def efeitos37 : Date :=
  if entradaEmVigor.m = 12 then ⟨entradaEmVigor.y + 1, 1, 1⟩ else ⟨entradaEmVigor.y, entradaEmVigor.m + 1, 1⟩

theorem efeitos37_val : efeitos37 = ⟨2025, 2, 1⟩ := by decide

/-- Source: Lei 45-A/2024 [decreto] art. 49 (vigor 1900-01-01). Rail retirees: pension plus up to 75 % of the pay;
the paid amount (10⁻⁵ cent) is admissible if within that maximum. -/
def ferroviarioAdmissivel (pensao remuneracao : Cents) (pago : Int) : Bool :=
  decide (scaled pensao cem ≤ pago) && decide (pago ≤ scaled pensao cem + scaled remuneracao parcela37)

/-- The rail maximum equals the full-time amount of a retired doctor. -/
theorem ferroviario_max_igual_medicos (p r : Cents) (h : Nat) (hr : 0 ≤ r) :
    ferroviarioAdmissivel p r (remuneracaoMedico p r h h) = true ∧
    ferroviarioAdmissivel p r (remuneracaoMedico p r h h + 1) = false := by
  simp only [ferroviarioAdmissivel, remuneracaoMedico, scaled, parcela37, cem, Nat.lt_irrefl, if_false]
  unfold Cents at *
  constructor <;> simp <;> omega

/-! ## Art. 38 — INEM -/

/-- Source: Lei 45-A/2024 [decreto] art. 38 (vigor 1900-01-01). In 2025, competitions opened by despacho of the
health minister aim at hiring at least 400 pre-hospital emergency technicians for INEM. -/
def cumpre38 (anoAbertura : Nat) (despachoSaude : Bool) (vagasTecnicos : Nat) : Bool :=
  anoAbertura == 2025 && despachoSaude && decide (400 ≤ vagasTecnicos)

/-! ## Art. 46 — Água e saneamento -/

/-- A worker for art. 46 n.º 1. -/
structure Trabalhador46 where
  /-- open-ended or fixed-term individual contract -/
  contratoIndividual : Bool
  celebracao : Date
  empresaFimConcessao : Bool
  acordoTripartido : Bool
  cedenciaEm2025 : Bool
  afetoAoServico : Bool
  necessario : Bool

/-- Source: Lei 45-A/2024 [decreto] art. 46 n.º 1 (vigor 1900-01-01). May transit to the residual staff map at the
transition date, keeping the pay status. -/
def podeTransitar46 (t : Trabalhador46) (dataTransicao : Date) : Bool :=
  t.contratoIndividual && decide (⟨t.celebracao.y + 1, t.celebracao.m, t.celebracao.d⟩ ≤ dataTransicao) &&
  t.empresaFimConcessao && t.acordoTripartido && t.cedenciaEm2025 && t.afetoAoServico && t.necessario

/-- Source: Lei 45-A/2024 [decreto] art. 46 n.º 7 (vigor 1900-01-01). Contracts concluded between the start of the
installation of the municipal services and the opening of the competition count as fixed-term CTFP. -/
def contaComoTermo46 (celebracao inicioInstalacao aberturaConcurso : Date) : Bool :=
  decide (inicioInstalacao ≤ celebracao) && decide (celebracao ≤ aberturaConcurso)

/-- Source: Lei 45-A/2024 [decreto] art. 46 n.º 8 (vigor 1900-01-01). A fixed-term CTFP may be extended up to the end
of the competition. -/
def prorrogacaoValida46 (novoTermo fimProcedimento : Date) : Bool := decide (novoTermo ≤ fimProcedimento)

/-! ## Art. 50 — Reserva, pré-aposentação, disponibilidade -/

/-- The grounds of art. 50 n.º 1. -/
inductive Fundamento50 where
  | saude (atestada : Bool)
  | limiteIdadeOuPermanencia
  | condicoesGerais (condicoesEstatutarias : Bool) (anosServico idade : Nat)
  | exclusaoPromocao (consequenciaEstatutaria : Bool)
  | condicoesReunidasAEntradaEmVigor
  | outro

/-- Source: Lei 45-A/2024 [decreto] art. 50 n.º 1 b) (vigor 1900-01-01). Minimum service: 36 years. -/
def anosServico50 : Nat := 36
/-- Source: Lei 45-A/2024 [decreto] art. 50 n.º 1 b) (vigor 1900-01-01). Minimum age: 55. -/
def idade50 : Nat := 55

/-- Source: Lei 45-A/2024 [decreto] art. 50 n.º 1 (vigor 1900-01-01). The ground admits the passage. -/
def fundamentoAdmite : Fundamento50 → Bool
  | .saude a => a
  | .limiteIdadeOuPermanencia => true
  | .condicoesGerais c s i => c && decide (anosServico50 ≤ s) && decide (idade50 ≤ i)
  | .exclusaoPromocao e => e
  | .condicoesReunidasAEntradaEmVigor => true
  | .outro => false

/-- Source: Lei 45-A/2024 [decreto] art. 50 n.os 1, 2 (vigor 1900-01-01). Passage allowed: admissible ground and
within the annual contingent. -/
def passagemPermitida (f : Fundamento50) (passagensNoAno contingente : Nat) : Bool :=
  fundamentoAdmite f && decide (passagensNoAno < contingente)

theorem b_exige_ambos :
    fundamentoAdmite (.condicoesGerais true 35 60) = false ∧
    fundamentoAdmite (.condicoesGerais true 40 54) = false ∧
    fundamentoAdmite (.condicoesGerais true 36 55) = true := by decide

/-! ## Art. 53, 55 — Empresas públicas -/

/-- Source: Lei 45-A/2024 [decreto] art. 53 n.º 1 (vigor 1900-01-01). Global debt growth of public companies at most
2 % (computed as the budget-execution decree-law defines). -/
def cumpre53 (dividaAnterior dividaAtual : Cents) : Bool := ateAcrescido dividaAtual dividaAnterior 2000

/-- Source: Lei 45-A/2024 [decreto] art. 55 n.º 1 (vigor 1900-01-01). Aggravation: arrears over 90 days at year end
plus additional appropriations over the initial budget exceed the arrears at the end of the previous year. -/
def agravamento55 (atrasos90 dotacoesAdicionais atrasosAnoAnterior : Cents) : Bool :=
  decide (atrasos90 + dotacoesAdicionais > atrasosAnoAnterior)

/-- Source: Lei 45-A/2024 [decreto] art. 55 n.os 2, 4 (vigor 1900-01-01). Days: report within 10 of the legal
certification of accounts; reply within 20 of the communication. -/
def prazoReporte55 : Nat := 10
/-- Source: Lei 45-A/2024 [decreto] art. 55 n.º 4 (vigor 1900-01-01). Contraditório within 20 days of the communication. -/
def prazoContraditorio55 : Nat := 20
/-- Source: Lei 45-A/2024 [decreto] art. 55 n.º 3 (vigor 1900-01-01). Finance minister's contrary decision within 60
days of the certification. -/
def prazoDecisao55 : Nat := 60

/-- Source: Lei 45-A/2024 [decreto] art. 55 n.º 3 (vigor 1900-01-01). No management incentives and dissolution of the
board, unless the finance minister decides otherwise within 60 days of the certification (day offset). -/
def consequencias55 (agravamento : Bool) (decisaoContrariaDia : Option Nat) : Bool :=
  agravamento && !(match decisaoContrariaDia with | some d => decide (d ≤ prazoDecisao55) | none => false)

/-- With a timely report, the contraditório always ends before the minister's 60-day window closes. -/
theorem contraditorio_antes_decisao (diaComunicacao : Nat) (h : diaComunicacao ≤ prazoReporte55) :
    diaComunicacao + prazoContraditorio55 ≤ prazoDecisao55 := by
  simp only [prazoReporte55, prazoContraditorio55, prazoDecisao55] at *; omega

theorem agravamento_com_atrasos_a_descer : agravamento55 90 20 100 = true := by decide

/-! ## Art. 65, 66, 68, 69, 70, 72 — Segurança social -/

/-- A social-security credit/debt for art. 65. -/
structure Credito65 where
  semJustificacao : Bool := false
  insuficientementeDocumentado : Bool := false
  semBensPenhoraveis : Bool := false
  /-- debt for contributions, benefits or rents -/
  porContribuicoesPrestacoesRendas : Bool := false
  montante : Cents := 0
  idadeAnos : Nat := 0

/-- Source: Lei 45-A/2024 [decreto] art. 65 (vigor 1900-01-01). Threshold for small debts: 50 €. -/
def pequenoMontante65 : Cents := 50 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 65 (vigor 1900-01-01). The Government may annul the credit/debt. -/
def anulavel65 (c : Credito65) : Bool :=
  c.semJustificacao || c.insuficientementeDocumentado || c.semBensPenhoraveis ||
  (c.porContribuicoesPrestacoesRendas &&
    (decide (20 ≤ c.idadeAnos) || (decide (c.montante < pequenoMontante65) && decide (10 ≤ c.idadeAnos))))

/-- Cliff at 50 €: a 10-year-old debt of 49,99 € may be annulled, one of 50,00 € not. -/
theorem cliff65 :
    anulavel65 { porContribuicoesPrestacoesRendas := true, montante := 4999, idadeAnos := 10 } = true ∧
    anulavel65 { porContribuicoesPrestacoesRendas := true, montante := 5000, idadeAnos := 10 } = false := by decide

/-- Source: Lei 45-A/2024 [decreto] art. 66 n.º 1 (vigor 1900-01-01). Transferred to the FEFSS: annual previdencial
balance (if positive), property sale proceeds, onerosidade revenue. -/
def transferenciaFEFSS (saldoPrevidencial alienacao onerosidade : Cents) : Cents :=
  max 0 saldoPrevidencial + alienacao + onerosidade

/-- Source: Lei 45-A/2024 [decreto] art. 66 n.º 2 (vigor 1900-01-01). FEFSS investment in the FNRE: at most 50 000 000 €. -/
def limiteFNRE : Cents := 50000000 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 66 n.º 2 (vigor 1900-01-01). The FNRE participation is within the cap. -/
def participacaoFNREPermitida (investimentoGlobal : Cents) : Bool := decide (investimentoGlobal ≤ limiteFNRE)

/-- Source: Lei 45-A/2024 [decreto] art. 66 n.º 4 (vigor 1900-01-01). IGFSS property used by another public entity
without a lease: onerosidade rules apply until a lease is signed. -/
def aplicaOnerosidade66 (ocupadoPorEntidadePublica semContrato : Bool) : Bool := ocupadoPorEntidadePublica && semContrato

/-- Source: Lei 45-A/2024 [decreto] art. 66 n.º 5 (vigor 1900-01-01). Bonificação: low-density territory, occupied at
entry into force without lease or onerosidade payment, used for relevant public or social interest. -/
def bonificacao66 (baixaDensidade ocupadoAEntradaEmVigor semContratoOuPagamento finsRelevantes : Bool) : Bool :=
  baixaDensidade && ocupadoAEntradaEmVigor && semContratoOuPagamento && finsRelevantes

/-- Source: Lei 45-A/2024 [decreto] art. 68 n.º 1 (vigor 1900-01-01). Own revenue from budgeted contributions, by
body: IEFP, AD&C, ACT, ANQEP, DGERT (euros). -/
def receitas68 : List (String × Nat) :=
  [("IEFP", 986079679), ("AD&C", 4224672), ("ACT", 44070600), ("ANQEP", 7016751), ("DGERT", 5295660)]

/-- Source: Lei 45-A/2024 [decreto] art. 68 n.º 2 (vigor 1900-01-01). Own revenue of the Azores and Madeira (euros). -/
def receitasRegioes68 : Nat × Nat := (13136480, 15334484)

theorem total68 :
    (receitas68.map Prod.snd).foldl (· + ·) 0 = 1046687362 ∧
    receitasRegioes68.1 + receitasRegioes68.2 = 28470964 := by decide

/-- Source: Lei 45-A/2024 [decreto] art. 69 n.º 2 (vigor 1900-01-01). Benefits of year `ano` reported to the AT by the
end of February of the following year. -/
def prazoN2_69 (ano : Nat) : Date := ⟨ano + 1, 2, Date.daysInMonth (ano + 1) 2⟩

/-- Source: Lei 45-A/2024 [decreto] art. 69 n.º 3 (vigor 1900-01-01). IRS income sent within 60 days of the IRS
filing deadline. -/
def prazoN3_69 (prazoIRS : Date) : Date := prazoIRS.addDays 60

/-- Source: Lei 45-A/2024 [decreto] art. 69 n.º 3 (vigor 1900-01-01). Alterations: by the end of the second month
after the month of the alteration. -/
def prazoAlteracao69 (alteracao : Date) : Date :=
  let t := alteracao.m + 2
  let (y, m) := if t > 12 then (alteracao.y + 1, t - 12) else (alteracao.y, t)
  ⟨y, m, Date.daysInMonth y m⟩

theorem prazos69 :
    prazoN2_69 2027 = ⟨2028, 2, 29⟩ ∧ prazoN2_69 2025 = ⟨2026, 2, 28⟩ ∧
    prazoAlteracao69 ⟨2025, 11, 15⟩ = ⟨2026, 1, 31⟩ := by decide

/-- Source: Lei 45-A/2024 [decreto] art. 70 (vigor 1900-01-01). VAT transfer to social security for 2025 (euros). -/
def transferenciaIVA : Nat := 1138218797

/-- Source: Lei 82/2023 [decreto] art. 87 (vigor 1900-01-01). The same transfer for 2024 (euros). -/
def transferenciaIVA2024 : Nat := 1085051284

theorem iva_aumento : transferenciaIVA - transferenciaIVA2024 = 53167513 := by decide

/-- Payments under art. 72. -/
inductive Pagamento72 where
  | compensacaoAnoCorrente
  | contribuicaoAnoCorrente
  | contribuicaoSobreCompensacao (dataPagamentoCompensacao : Date)

/-- Source: Lei 45-A/2024 [decreto] art. 72 n.os 1, 2 (vigor 1900-01-01). For former Pego workers covered by the
just-transition mechanism, the Government pays current-year compensations and contributions, and contributions on
compensations paid until the end of 2024. -/
def pagoPeloGoverno72 (abrangido : Bool) : Pagamento72 → Bool
  | .compensacaoAnoCorrente => abrangido
  | .contribuicaoAnoCorrente => abrangido
  | .contribuicaoSobreCompensacao d => abrangido && decide (d ≤ ⟨2024, 12, 31⟩)

/-- Source: Lei 45-A/2024 [decreto] art. 72 n.os 3, 4 (vigor 1900-01-01). Contribution (10⁻⁵ cent) on the reference
pay at the date the contract ended, at the portaria rate (parameter); financed by the Fundo Ambiental. -/
def contribuicao72 (remuneracaoReferenciaCessacao : Cents) (taxaPortaria : Rate) : Int :=
  scaled remuneracaoReferenciaCessacao taxaPortaria

/-! ## Art. 76 — Empréstimos -/

/-- Source: Lei 45-A/2024 [decreto] art. 76 n.º 1 (vigor 1900-01-01). Government lending limit: 6 000 000 000 €. -/
def limiteEmprestimos : Cents := 6000000000 * euro
/-- Source: Lei 45-A/2024 [decreto] art. 76 n.º 2 (vigor 1900-01-01). Additional SFA lending limit: 2 035 000 000 €. -/
def limiteSFA : Cents := 2035000000 * euro
/-- Source: Lei 82/2023 [decreto] art. 99 n.º 1 (vigor 1900-01-01). The 2024 Government limit: 5 000 000 000 €. -/
def limiteEmprestimos2024 : Cents := 5000000000 * euro
/-- Source: Lei 82/2023 [decreto] art. 99 n.º 2 (vigor 1900-01-01). The 2024 SFA limit: 2 035 000 000 €. -/
def limiteSFA2024 : Cents := 2035000000 * euro

/-- Source: Lei 45-A/2024 [decreto] art. 76 n.os 1, 5 (vigor 1900-01-01). Contracted amount (with capitalized
interest), minus restructuring/consolidation and EU-funded repayable subsidies, within 6 000 M€ plus 2025 repayments. -/
def dentroLimite76 (contratado reestruturacao subsidiosFundosEuropeus reembolsos2025 : Cents) : Bool :=
  decide (contratado - reestruturacao - subsidiosFundosEuropeus ≤ limiteEmprestimos + reembolsos2025)

/-- Source: Lei 45-A/2024 [decreto] art. 76 n.º 2 (vigor 1900-01-01). SFA loans, minus restructuring, within 2 035 M€. -/
def dentroLimiteSFA76 (contratado reestruturacao : Cents) : Bool :=
  decide (contratado - reestruturacao ≤ limiteSFA)

/-- Ranking of a credit in insolvency. -/
inductive Graduacao76 where
  | privilegioMobiliarioGeralAParDo17H3
  | regimeGeral
  deriving DecidableEq, Repr

/-- Source: Lei 45-A/2024 [decreto] art. 76 n.º 4 (vigor 1900-01-01). State-aid credits (art. 107 TFEU) have a general
movable privilege, ranked with the credits of CIRE art. 17-H n.º 3. -/
def graduacao76 (auxilioEstado : Bool) : Graduacao76 :=
  if auxilioEstado then .privilegioMobiliarioGeralAParDo17H3 else .regimeGeral

theorem emprestimos_aumento :
    limiteEmprestimos - limiteEmprestimos2024 = 1000000000 * euro ∧ limiteSFA = limiteSFA2024 := by decide

end Law.Acts.Lei_45_A_2024.P038
