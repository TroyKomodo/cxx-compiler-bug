import pollcoro;
import helper;

int main() {
    pollcoro::block_on(helper::async(0));
}
