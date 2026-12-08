public class Algo implements Runnable {
    private final int x;
    private final int y;
    private int result;

    public Algo(int x, int y) {
        this.x = x;
        this.y = y;
    }

    @Override
    public void run() {
        try {
            System.out.println("Long task started...");
            Thread.sleep(1000);
        } catch (InterruptedException e) {
            throw new RuntimeException(e);
        }

        this.result = x + y;
        System.out.println("Sum: " + result);
    }

    public int getResult() {
        return result;
    }
}
