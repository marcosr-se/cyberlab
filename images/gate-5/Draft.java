import java.io.Serializable;

/** A request that a customer has not finished, kept in a file. */
public class Draft implements Serializable {
    private static final long serialVersionUID = 1;

    public final String what, problem;

    public Draft(String what, String problem) { this.what = what; this.problem = problem; }
}
