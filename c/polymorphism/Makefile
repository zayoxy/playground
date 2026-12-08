CC=gcc
BUILD_DIR=build

all: polymorphism
	./$(BUILD_DIR)/$<

clean:
	@echo "Cleaning build directory '$(BUILD_DIR)'..."
	rm -rf "$(BUILD_DIR)"

build:
	mkdir -p $(BUILD_DIR)

polymorphism: polymorphism.c build
	@echo "Building $@ to output directory '$(BUILD_DIR)'..."
	$(CC) -o "$(BUILD_DIR)/$@" "$@.c"
