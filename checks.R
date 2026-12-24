# Run with Rscript checks.R. Inputs are the invented observations and model
# assumptions. Compare unrounded results, then print the page output.
same <- function(a, b, tol = 1e-10) {
  if (!isTRUE(all.equal(as.numeric(a), as.numeric(b), tolerance = tol)))
    stop("Mismatch: ", paste(a, collapse=", "), " vs ", paste(b, collapse=", "))
}
# Integrate the density directly as an independent check on CDFs and cutoffs.
area <- function(f, a, b) integrate(f, a, b, rel.tol=1e-12)$value
phi <- function(u) exp(-u^2/2)/sqrt(2*pi)
mom <- function(x) {
  n <- length(x)
  avg <- sum(x)/n
  v <- (sum(x^2)-n*avg^2)/(n-1)
  same(c(avg,v),c(mean(x),var(x)))
  c(n,avg,v)
}

# samples-clt.md, example 1
# BEGIN
se <- 6 / sqrt(16)
z <- (10.5 - 12) / se
print(round(c(se, z, pnorm(z)), 3))
# END
v <- sum(rep(6^2,16))/16^2
same(c(v,se,z),c(2.25,1.5,-1))
same(se,sqrt(v))
same(z,(16*10.5-16*12)/sqrt(16*6^2))
same(pnorm(z),area(phi,-Inf,z))
same(pnorm(z),pnorm(10.5,12,se))

# samples-clt.md, example 2
# BEGIN
x <- c(-2, 1, 4)
p <- c(0.2, 0.5, 0.3)
mu <- sum(x * p)
dx <- sum(x^2 * p) - mu^2
es <- 144 * mu
s <- sqrt(144 * dx)
z <- (c(162, 225) - es) / s
print(round(c(mu, dx, es, s, z, pnorm(z), diff(pnorm(z))), 3))
# END
pop <- rep(x, c(2,5,3))
same(sum(p),1)
same(round(diff(pnorm(z)),3),0.775)
same(c(mu,sum(x^2*p),dx),c(mean(pop),mean(pop^2),mean((pop-mean(pop))^2)))
same(c(mu,sum(x^2*p),dx,es,s^2,s),c(1.3,6.1,4.41,187.2,635.04,25.2))
same(c(es,s^2),c(sum(rep(mu,144)),sum(rep(dx,144))))
same(z,(c(162,225)/144-mu)/sqrt(dx/144))
same(z,c(-1,1.5))
same(pnorm(z),sapply(z,function(b) area(phi,-Inf,b)))
same(diff(pnorm(z)),area(phi,z[1],z[2]))
# Check yourself: sample size factor and sample variance
same(sqrt(1/4),1/sqrt(4))
same(sqrt(1/4),0.5)
same(sqrt(4),2)
same(sum((c(3,6,9)-6)^2),18)
same(mom(c(3,6,9)),c(3,6,9))
same(sum((c(3,6,9)-6)^2),2*9)

# estimators.md, example 1
# BEGIN
x <- c(7, 5, 11, 9, 5)
print(c(mean(x), (mean(x) - 3) / 2))
# END
y <- (x-3)/2
same(sum(x),3*length(y)+2*sum(y))
same(c(length(x),sum(x),mean(x),mean(y)),c(5,37,7.4,2.2))
same((mean(x)-3)/2,sum(y)/length(y))

# estimators.md, example 2
# BEGIN
library(stats4)
r <- c(0.6, 1.2, 0.9, 1.5, 0.8, 1.1)
x <- r^2
nll <- function(lambda) -sum(log(dexp(x, rate = lambda)))
fit <- mle(nll, start = list(lambda = 1), lower = 0.001)
rate <- 1 / mean(x)
print(round(c(sum(x), mean(x), unname(coef(fit)), rate,
              pexp(1.5^2, rate, lower.tail = FALSE)), 3))
# END
same(sum(x),drop(crossprod(r)))
same(c(length(x),sum(x),1.5^2),c(6,6.71,2.25))
same(mean(x),sum(x)/length(x))
same(rate,length(x)/sum(x))
same(round(c(mean(x),rate,exp(-2.25*rate)),3),c(1.118,0.894,0.134))
same(nll(rate),sum(x)*rate-length(x)*log(rate))
same(coef(fit),rate,1e-5)
same(round(coef(fit),3),round(rate,3))
same(pexp(1.5^2,rate,lower.tail=FALSE),exp(-rate*2.25))
# Check yourself: unbiased variance vs normal MLE
x <- c(2,4,6)
same(mom(x),c(3,4,4))
same(sum((x-mean(x))^2),8)
same(mean((x-mean(x))^2),var(x)*2/3)
same(round(8/3,3),2.667)
same(round(mean((x-mean(x))^2),3),2.667)

# parametric-tests.md, example 1
# BEGIN
alpha <- 0.05
z <- (41.8 - 40) / (5 / sqrt(25))
print(round(c(z, qnorm(1 - alpha/2), 2 * pnorm(-abs(z))), 3))
# END
same(5/sqrt(25),sqrt(sum(rep(25,25))/25^2))
same(c(5/sqrt(25),z,alpha/2),c(1,1.8,0.025))
same(z,(41.8*25-40*25)/sqrt(25*25))
same(area(phi,qnorm(1-alpha/2),Inf),alpha/2)
same(2*pnorm(-abs(z)),1-area(phi,-abs(z),abs(z)))
stopifnot(abs(z)<qnorm(1-alpha/2),2*pnorm(-abs(z))>alpha)

# parametric-tests.md, example 2
# BEGIN
x <- c(18, 21, 20, 23, 19, 22)
y <- c(16, 19, 17, 20, 18)
test <- t.test(x, y, alternative = "greater", var.equal = TRUE)
df <- unname(test$parameter)
print(round(c(mean(x), mean(y), var(x), var(y), df,
              unname(test$statistic), qt(0.95, df), test$p.value), 3))
# END
same(mom(x),c(6,20.5,3.5))
same(mom(y),c(5,18,2.5))
n <- length(x)
m <- length(y)
same(df,n+m-2)
same(c(n-1,m-1,df,1-alpha,mean(x)-mean(y)),c(5,4,9,0.95,2.5))
sp2 <- ((n-1)*var(x)+(m-1)*var(y))/df
se <- sqrt(sp2*(1/n+1/m))
t0 <- (mean(x)-mean(y))/se
same(c(sp2,sqrt(sp2),se,t0),c(27.5/9,test$stderr/sqrt(1/n+1/m),test$stderr,test$statistic))
same(sp2*df,sum((x-mean(x))^2)+sum((y-mean(y))^2))
td <- function(u) (1+u^2/df)^(-(df+1)/2)/(sqrt(df)*beta(0.5,df/2))
same(area(td,qt(0.95,df),Inf),alpha)
same(area(td,t0,Inf),test$p.value)
stopifnot(t0>qt(0.95,df),test$p.value<alpha)
print(round(c(sp2,sqrt(sp2),se),3))
# Check yourself: reversing groups preserves the one-sided probability
revtest <- t.test(y,x,alternative="less",var.equal=TRUE)
same(revtest$statistic,-t0)
same(round(c(revtest$statistic,revtest$p.value),3),c(-2.362,0.021))
same(revtest$p.value,area(td,t0,Inf))

# --- Added in the review ---------------------------------------------------------------------------------------------
# samples-clt.md: the exact probability of example 2 (all positions, by convolution), B(400, 0.1) and example 3
d <- 1
for (i in 1:144) d <- 0.2*c(d,0,0) + 0.5*c(0,d,0) + 0.3*c(0,0,d)
pos <- seq(-288, 576, by=3)
same(c(sum(d), sum(d*pos)), c(1, 187.2), 1e-9)
same(round(sum(d[pos>=162 & pos<=225]),3), 0.796)
same(c(400*0.1, sqrt(400*0.1*0.9), round(pnorm(1),3)), c(40, 6, 0.841))
enough <- function(n) 2*pnorm(0.1*sqrt(n)/2) - 1
same(ceiling((1.96*2/0.1)^2), 1537)
stopifnot(enough(1537) >= 0.95, enough(1536) < 0.95)
# estimators.md, example 3: a density, E(X^2) = theta, and the maximum found by a numeric search
x <- c(1,2,2,3,1)
dens <- function(u, th) 2*u/th*exp(-u^2/th)
for (th in c(0.5,2,3.8)) same(c(area(function(u) dens(u,th),0,Inf), area(function(u) u^2*dens(u,th),0,Inf)), c(1,th), 1e-8)
same(optimize(function(th) sum(log(dens(x,th))), c(0.1,50), maximum=TRUE, tol=1e-10)$maximum, 3.8, 1e-5)
# estimators.md, example 4
f <- c(12,20,18); v <- c(0,1,3)
pr <- function(p) c(2*p/5, 3*p/5, 1-p)
same(sum(v*pr(0.3)), 3-12*0.3/5)
same(uniroot(function(p) sum(v*pr(p)) - sum(v*f)/50, c(0.01,0.99), tol=1e-12)$root, (3-1.48)*5/12, 1e-9)
same(optimize(function(p) sum(f*log(pr(p))), c(0.01,0.99), maximum=TRUE, tol=1e-10)$maximum, 0.64, 1e-5)
# estimators.md, the table of results: U(0, b) aside, each maximum is found by a search
s <- c(2,5,3,4,1)
top <- function(g, a, b) optimize(g, c(a,b), maximum=TRUE, tol=1e-10)$maximum
same(top(function(l) sum(dpois(s,l,log=TRUE)),0.01,20), mean(s), 1e-5)
same(top(function(l) sum(dexp(s,l,log=TRUE)),0.01,20), 1/mean(s), 1e-5)
same(top(function(p) sum(dbinom(s,8,p,log=TRUE)),0.01,0.99), mean(s)/8, 1e-5)
same(top(function(p) sum(dgeom(s-1,p,log=TRUE)),0.01,0.99), 1/mean(s), 1e-5)
same(top(function(w) sum(dnorm(s,mean(s),sqrt(w),log=TRUE)),0.01,20), mean((s-mean(s))^2), 1e-5)
# parametric-tests.md, example 2: the variances
x <- c(18,21,20,23,19,22); y <- c(16,19,17,20,18)
same(var.test(x,y)$statistic, 3.5/2.5)
same(qf(0.025,5,4), 1/qf(0.975,4,5))
same(round(c(qf(0.975,5,4), qf(0.975,4,5), qf(0.025,5,4)),3), c(9.364,7.388,0.135))
same(var.test(x,y)$p.value, 2*min(pf(1.4,5,4), 1-pf(1.4,5,4)))
# parametric-tests.md, example 3
same(c(choose(12,10),choose(12,11),choose(12,12)), c(66,12,1))
same(1-pbinom(9,12,0.5), 79/4096)
same(pbinom(9,12,0.8), sum(choose(12,0:9)*0.8^(0:9)*0.2^(12-0:9)))
same(round(c(79/4096, pbinom(9,12,0.8), 1-pbinom(9,12,0.8)),3), c(0.019,0.442,0.558))
cat("All checks passed.\n")
