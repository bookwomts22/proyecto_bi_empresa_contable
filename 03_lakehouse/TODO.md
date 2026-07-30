# TODO - Pipeline Lakehouse desde Datahouse

## Estado
- [x] Plan aprobado
- [x] **Fase 1: Bronze** — Refactorizar `pipeline_bronze.py` (origen → datahouse MySQL)
- [x] **Fase 2: Silver** — Refactorizar `pipeline_silver.py` (procesar dim/fact/vistas)
- [x] **Fase 3: Gold** — Refactorizar `pipeline_gold.py` (star schema + vistas)
- [x] **Fase 4: Orquestador** — Crear `orquestador.py` (bronze → silver → gold)
- [ ] **Prueba** — Ejecutar pipeline completo
  - [ ] `python orquestador.py --modo full`

