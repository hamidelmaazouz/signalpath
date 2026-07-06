# ==========================================================================
# Parameter Configuration Variables
# ==========================================================================
PROJECT   = buzzer_test
IMAGE     = quartus-prime-lite:18.1

FPGA_PART = ep4ce6
CABLE     = usb-blaster

# ==========================================================================
# DEFAULT RULE
# ==========================================================================
all: sim compile

# ==========================================================================
# LOCAL SIMULATION FLOW
# ==========================================================================
sim:
	@echo "🖥️ Compiling Verilog testbench natively on Mac..."
	iverilog -o $(PROJECT)_sim.out $(PROJECT).v $(PROJECT)_tb.v
	@echo "🏃 Running simulation engine to generate waveform tracking data..."
	vvp $(PROJECT)_sim.out

view: sim
	@echo "📊 Launching Surfer..."
	surfer simulation.vcd &

view-gtk: sim
	@echo "📊 Launching GTKWave (Legacy Viewer)..."
	gtkwave simulation.vcd &

# ==========================================================================
# HARDWARE SYNTHESIS FLOW (Intel Quartus via Docker AMD64 Emulation)
# ==========================================================================
compile:
	@echo "🚀 Launching Quartus 18.1"
	docker run --rm --platform linux/amd64 \
		--env QENV_DISABLE_CPU_CHECK=1 \
		--env LC_ALL=C \
		-v /sys:/sys:ro \
		-v "$$(dirname $$(pwd))":/workspace \
		-w /workspace/$(PROJECT) \
		$(IMAGE) \
		quartus_sh --flow compile $(PROJECT)

	@echo "🔄 Converting SOF to RBF format..."
	docker run --rm --platform linux/amd64 \
		-v "$$(dirname $$(pwd))":/workspace \
		-w /workspace/$(PROJECT) \
		$(IMAGE) \
		quartus_cpf -c $(PROJECT).sof $(PROJECT).rbf

flash:
	@echo "🔌 Flashing the RZ-EasyFPGA board natively..."
	openfpgaloader -c $(CABLE) --fpga-part $(FPGA_PART) $(PROJECT).rbf

clean:
	@echo "🧹 Cleaning up simulation and project build logs..."
	rm -rf db incremental_db greybox_tmp *.qws *.sof *.pof *.rpt *.summary *.pin *.done *.jdi *.sld *.rbf *.smsg $(PROJECT)_sim.out simulation.vcd
