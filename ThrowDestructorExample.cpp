#include <stdexcept>

void throws() {
    throw std::runtime_error("catch me");
}

struct Throws {
~Throws() {
throws();
}
};

int main(int, char**) {

{
Throws t;
}
return 0;
}

