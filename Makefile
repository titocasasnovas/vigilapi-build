.PHONY: build-venv run-backend run-detector

build-venv:
	bash opt/vigilpi/bin/bootstrap_venv.sh

run-backend:
	/opt/vigilpi/venv/bin/uvicorn opt.vigilpi.backend.app.main:app --host 0.0.0.0 --port 8000

run-detector:
	opt/vigilpi/bin/detector.py --camera /dev/video0
