# Run with Rscript m3/checks-1.R. Only base R and stats are needed.
# The blocks between BEGIN and END are the code printed on the pages.
# Data and model settings are inputs. Test unrounded answers before display.
same <- function(a,b,tol=1e-9) {
  if (!isTRUE(all.equal(as.numeric(a),as.numeric(b),tolerance=tol)))
    stop("Mismatch: ",paste(a,collapse=" "), " vs ",paste(b,collapse=" "))
}
area <- function(f,l,h) integrate(f,l,h,rel.tol=1e-11)$value
phi <- function(x) exp(-x^2/2)/sqrt(2*pi)
chi <- function(v) function(x) x^(v/2-1)*exp(-x/2)/(2^(v/2)*gamma(v/2))
student <- function(v) function(x) (1+x^2/v)^(-(v+1)/2)/(sqrt(v)*beta(0.5,v/2))
fisher <- function(n,m) function(x)
  (n/m)^(n/2)*x^(n/2-1)/(beta(n/2,m/2)*(1+n*x/m)^((n+m)/2))
moments <- function(f,l,h,mu,v) {
  same(area(f,l,h),1)
  same(area(function(x) x*f(x),l,h),mu)
  same(area(function(x) (x-mu)^2*f(x),l,h),v)
}
# Compare Pearson by hand, a second algebraic form and chisq.test.
pearson <- function(test,e,v,alpha=.05) {
  o <- test$observed
  same(test$expected,e)
  same(sum(e),sum(o))
  stopifnot(min(e)>=5)
  terms <- (o-e)^2/e
  stat <- sum(terms)
  same(stat,sum(o^2/e)-sum(o))
  same(stat,test$statistic)
  cutoff <- qchisq(1-alpha,v)
  same(area(chi(v),cutoff,Inf),alpha)
  pv <- pchisq(stat,v,lower.tail=FALSE)
  same(pv,area(chi(v),stat,Inf))
  if(v==test$parameter) same(test$p.value,pv)
  stopifnot((stat>cutoff)==(pv<alpha))
  print(round(terms,5))
  print(round(c(stat,cutoff,pv,reject=as.integer(stat>cutoff)),6))
}
tablecheck <- function(tab,test,expected) {
  n <- sum(tab)
  rr <- rowSums(tab)
  cc <- colSums(tab)
  same(outer(rr,cc)/n,expected)
  same(test$parameter,(nrow(tab)-1)*(ncol(tab)-1))
  same(test$statistic,n*(sum(tab^2/outer(rr,cc))-1))
  print(rr); print(cc)
  pearson(test,expected,test$parameter)
}

# chi-square-tests.md, example 1
# BEGIN
obs <- c(52, 45, 26, 21)
w <- c(5, 3, 2, 2)
fit <- chisq.test(obs, p = w / sum(w))
print(fit$expected)
print(round(c(unname(fit$statistic), qchisq(.95, 3), fit$p.value), 4))
# END
same(abs(obs-fit$expected),c(8,9,2,3))
same(3-1,2)
same(c(sum(obs),sum(w),fit$parameter),c(144,12,3))
same(w/sum(w),c(5/12,1/4,1/6,1/6))
pearson(fit,c(60,36,24,24),length(w)-1)

# chi-square-tests.md, example 2
# BEGIN
obs <- c(35, 81, 89, 39, 6)
phat <- sum((0:4) * obs) / (4 * sum(obs))
fit <- chisq.test(obs, p = dbinom(0:4, 4, phat))
v <- length(obs) - 1 - 1
s <- unname(fit$statistic)
print(round(fit$expected, 3))
print(round(c(phat, s, unname(fit$parameter), v,
              pchisq(s, v, lower.tail = FALSE)), 4))
# END
sample_x <- rep(0:4,obs)
same(c(length(sample_x),sum(sample_x),mean(sample_x),phat),c(250,400,1.6,.4))
same(phat,mean(sample_x)/4)
same(c(fit$parameter,v),c(4,3))
k <- 0:4
pearson(fit,250*c(1,4,6,4,1)*.4^k*.6^(4-k),v)

# chi-square-tests.md, example 3
# BEGIN
tab <- matrix(c(32, 20, 8, 28, 40, 22), nrow = 2, byrow = TRUE)
fit <- chisq.test(tab)
s <- unname(fit$statistic)
print(fit$expected)
print(round(c(s, qchisq(.95, 2), fit$p.value, sqrt(s/(s+sum(tab)))), 4))
# END
tablecheck(tab,fit,rbind(c(24,24,12),c(36,36,18)))
same(c(rowSums(tab),colSums(tab),sum(tab)),c(60,90,60,60,30,150))
same(sqrt(s/(s+sum(tab))),sqrt(1-1/sum(tab^2/outer(rowSums(tab),colSums(tab)))))

# chi-square-tests.md, example 4
# BEGIN
tab <- matrix(c(38, 22, 37, 53), nrow = 2, byrow = TRUE)
fit <- chisq.test(tab, correct = FALSE)
print(round(c(unname(fit$statistic), qchisq(.95, 1), fit$p.value), 4))
# END
same(c(60-38,90-37),tab[,2])
tablecheck(tab,fit,rbind(c(30,30),c(45,45)))
same(abs(tab-fit$expected),rep(8,4))
same(fit$statistic,2*(8^2/30)+2*(8^2/45))
same(fit$statistic,150*(38*53-22*37)^2/(60*90*75*75))
# chi-square-tests.md, Check yourself 1 and 2
pearson(chisq.test(c(24,28,38)),rep(30,3),2)
same(sum(c(24,28,38)),90)
same(c(3+9,2+8,7-1-2-1),c(sum(c(3,9)),sum(c(2,8)),3))
same(7-1,6)
same(c(3+9,2+8),c(12,10))
same(6-2-1,3)

# chi-t-f.md, example 1
# BEGIN
v <- 15 - 1
x <- v * 6 / 4
print(round(c(v, 2*v, x, pchisq(x, v, lower.tail = FALSE)), 3))
# END
same(c(v,2*v,x),c(14,28,21))
moments(chi(v),0,Inf,v,2*v)
same(pchisq(x,v,lower.tail=FALSE),area(chi(v),21,Inf))
same(x,6/(4/14))

# chi-t-f.md, example 2
# BEGIN
a <- .025
v <- 14
print(round(c(qnorm(1-a), qt(1-a, v), qchisq(a, v),
              qchisq(1-a, v)), 3))
# END
same(1-a,.975)
same((1-.95)/2,a)
same(area(phi,qnorm(1-a),Inf),a)
same(area(student(v),qt(1-a,v),Inf),a)
same(area(chi(v),0,qchisq(a,v)),a)
same(area(chi(v),qchisq(1-a,v),Inf),a)
same(area(chi(v),qchisq(a,v),qchisq(1-a,v)),1-2*a)
same(1-2*a,.95)
# chi-t-f.md, example 3
# BEGIN
v <- 11
b <- 1.7
print(round(c(v/(v-2), pt(b, v), 2*pt(b, v)-1,
              2*pt(b, v, lower.tail = FALSE)), 3))
# END
moments(student(v),-Inf,Inf,0,11/9)
same(pt(b,v),area(student(v),-Inf,b))
same(2*pt(b,v)-1,area(student(v),-b,b))
same(2*pt(b,v,lower.tail=FALSE),pf(b^2,1,v,lower.tail=FALSE))
# chi-t-f.md, example 4
# BEGIN
upper <- qf(.95, 12, 7)
print(round(c(upper, 1/upper, qf(.05, 7, 12), qf(.95, 7, 12)), 3))
# END
same(1/upper,qf(.05,7,12))
same(area(fisher(12,7),upper,Inf),.05)
same(area(fisher(7,12),0,1/upper),.05)
same(area(fisher(7,12),qf(.95,7,12),Inf),.05)
# chi-t-f.md, Check yourself
same(1-2*.04,.92)
same(c(18-1,2*.04,1-2*.04),c(17,.08,.92))
same(diff(pt(c(-1,1)*qt(.96,17),17)),.92)
same(area(student(17),qt(.96,17),Inf),.04)

# functions-of-rv.md, Formulas: affine binomial and maximum
k <- 0:7
p <- dbinom(k,7,.3)
y <- 3*k+2
same(sum(p[y==11]),choose(7,3)*.3^3*.7^4)
same(sum(p*y),3*7*.3+2)
same(sum(p*(y-sum(p*y))^2),9*7*.3*.7)
print(round(c(sum(p[y==11]),sum(p*y),9*7*.3*.7),3))
same((11-2)/3,3)
for (j in 1:6) same(mean(outer(1:6,1:6,pmax)==j),(2*j-1)/36)
same(6^2,36)
# functions-of-rv.md, example 1
# BEGIN
y <- 12
print(round(c(punif(sqrt(y), 2, 6),
              dunif(sqrt(y), 2, 6)/(2*sqrt(y))), 3))
# END
same(c(2^2,6^2,6-2,2*(6-2)),c(4,36,4,8))
same(punif(sqrt(y),2,6),(sqrt(y)-2)/4)
same(dunif(sqrt(y),2,6)/(2*sqrt(y)),1/(8*sqrt(y)))
same(area(function(t) 1/(8*sqrt(t)),4,y),punif(sqrt(y),2,6))
same(area(function(t) 1/(8*sqrt(t)),4,36),1)

# functions-of-rv.md, example 2
# BEGIN
y <- 1.75
print(round(c(pexp(y^2, rate = .32),
              2*y*dexp(y^2, rate = .32)), 3))
# END
same(c(2*.32,y^2,.32*y^2),c(.64,3.0625,.98))
p2 <- function(t) .64*t*exp(-.32*t^2)
same(pexp(y^2,.32),1-exp(-.98))
same(2*y*dexp(y^2,.32),p2(y))
same(area(p2,0,y),pexp(y^2,.32))
same(area(p2,0,Inf),1)

# functions-of-rv.md, example 3
# BEGIN
px <- function(x) pmax(2 - abs(x), 0) / 4
d <- function(u) (px(-sqrt(u)) + px(sqrt(u))) / (2*sqrt(u))
print(round(c(d(6-5.36), d(8.25-6)), 3))
# END
same(c(6-2^2,6+2^2,6-5.36,8.25-6),c(2,10,.64,2.25))
same(sqrt(c(.64,2.25)),c(.8,1.5))
same(area(px,-2,2),1)
G <- function(u) sqrt(u)-u/4
derivative <- function(f,u) (f(u+1e-5)-f(u-1e-5))/2e-5
for (u in c(.64,2.25)) {
  same(G(u),area(px,-sqrt(u),sqrt(u)))
  same(d(u),(2-sqrt(u))/(4*sqrt(u)))
  same(d(u),derivative(G,u))
  same(d(u),derivative(function(t) 1-G(6-t),6-u))
  same(d(u),derivative(function(t) G(t-6),6+u))
}
same(area(d,0,4),1)

# functions-of-rv.md, example 4
# BEGIN
y <- c(1.44, 12.25)
u <- sqrt(y)
print(round(punif(u, -2, 5) - punif(-u, -2, 5), 3))
print(round((dunif(u, -2, 5) + dunif(-u, -2, 5))/(2*u), 3))
# END
same(c((-2)^2,5^2,5-(-2),2*(5+2)),c(4,25,7,14))
same(u,c(1.2,3.5))
G <- function(t) ifelse(t<4,2*sqrt(t)/7,(sqrt(t)+2)/7)
p4 <- function(t) ifelse(t<4,1/(7*sqrt(t)),1/(14*sqrt(t)))
same(G(y),punif(u,-2,5)-punif(-u,-2,5))
same(p4(y),(dunif(u,-2,5)+dunif(-u,-2,5))/(2*u))
same(derivative(G,y),p4(y))
same(area(p4,0,4)+area(p4,4,25),1)
# functions-of-rv.md, Check yourself 1
x <- c(-3,0,2,3)
p <- c(.15,.25,.4,.2)
same(sum(p),1)
same(tapply(p,x^2,sum),c(.25,.4,.35))
same(sum(p[3*x-4>0]),.4+.2)
same(sum(p[x>4/3]),.6)
# functions-of-rv.md, Check yourself 2
same(c(-3*4+7,(-3)^2*4,sqrt(36), (2+5)/6),c(-5,36,6,7/6))
moments(function(x) dnorm((7-x)/3,4,2)/3,-Inf,Inf,-5,36)
same(pnorm(2,-5,6,lower.tail=FALSE),pnorm((7-2)/3,4,2))
same(1-pnorm(1.17),area(phi,1.17,Inf))
print(round(c(7/6,1-pnorm(1.17),1-pnorm(7/6)),5))
# functions-of-rv.md, Check yourself 3
x <- c(0,2); y <- c(1,3)
tab <- outer(c(.35,.65),c(.6,.4))
same(sum(tab),1)
same(tapply(tab,outer(x,y,"+"),sum),c(.21,.53,.26))
same(tapply(tab,outer(x,y,"+"),sum),c(.35*.6,.35*.4+.65*.6,.65*.4))
same(sum(tab[outer(x,y,"*")==0]),.35)
print(round(c(tapply(tab,outer(x,y,"+"),sum),.35),3))

# --- Added in the review ---------------------------------------------------------------------------------------------
# chi-square-tests.md, example 5: an exponential model, an open last class and merging
F <- function(x) 1-exp(-0.5*x)
p <- c(F(2)-F(0),F(4)-F(2),F(6)-F(4),1-F(6))
same(sum(p),1)
for (k in 1:3) same(p[k],area(function(x) 0.5*exp(-0.5*x),2*k-2,2*k))
same(round(p,4),c(.6321,.2325,.0855,.0498)); same(round(80*p,2),c(50.57,18.60,6.84,3.98))
same(46+20+9+5,80); stopifnot(80*p[3]>=5,80*p[4]<5)
q <- c(p[1:2],p[3]+p[4]); same(round(80*q[3],2),10.83)
s <- sum((c(46,20,14)-80*q)^2/(80*q))
same(s,sum(c(46,20,14)^2/(80*q))-80)
same(round(c(s,pchisq(s,2,lower.tail=FALSE)),4),c(1.4478,.4849))
same(pchisq(s,2,lower.tail=FALSE),exp(-s/2))
# functions-of-rv.md: the discrete example and the table of shortcuts
same(tapply(c(.2,.5,.3),c(-1,0,1)^2,sum),c(.5,.5))
same(c(7*.3,7*.3*.7,9*1.47),c(2.1,1.47,13.23))
for (y in c(.3,2)) { same(pexp(y/2,.8),pexp(y,.4)); same(punif(1-exp(-.8*y)),pexp(y,.8)) }
for (y in c(1,5)) same(punif(sqrt(y),0,3),sqrt(y)/3)
same(pchisq(2.25,1),2*pnorm(1.5)-1)
cat("All checks passed.\n")
