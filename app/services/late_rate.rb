# The share of complaints a company answered late, and the range the true share plausibly lies in.
# One late answer out of one is 100%, but it says little about the company. Ranking by the low end of the
# range (Wilson interval, 95%) puts a company near the top only when there is enough evidence.
LateRate = Data.define(:late, :settled) do
  const_set :Z, 1.96

  def share = settled.zero? ? 0.0 : late.fdiv(settled)

  def low = [ centre - margin, 0.0 ].max

  def high = settled.zero? ? 1.0 : [ centre + margin, 1.0 ].min

  private

  def z2 = self.class::Z**2

  def centre = settled.zero? ? 0.0 : (share + z2 / (2 * settled)) / (1 + z2 / settled)

  def margin
    return 0.0 if settled.zero?

    self.class::Z / (1 + z2 / settled) * Math.sqrt(share * (1 - share) / settled + z2 / (4 * settled**2))
  end
end
