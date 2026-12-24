# Rscript m3/checks-3.R. Uses base R and stats. BEGIN/END mark page code.
# Each given sample or model is an input. Tests use unrounded results.
same <- function(a,b,tol=1e-9) {
  if (!isTRUE(all.equal(as.numeric(a),as.numeric(b),tolerance=tol)))
    stop("Mismatch: ",paste(a,collapse=" "), " vs ",paste(b,collapse=" "))
}
area <- function(f,a,b) integrate(f,a,b,rel.tol=1e-11)$value
phi <- function(x) exp(-x^2/2)/sqrt(2*pi)
# Check mean, raw second moment and variance with centred sums.
mom <- function(x,p) {
  same(sum(p),1)
  u <- weighted.mean(x,p)
  v <- sum((x-u)^2*p)
  same(v,sum(x^2*p)-sum(x*p)^2)
  c(u,v+u^2,v)
}
# expectation-variance.md, example 1
# BEGIN
w <- 0:3
p <- dhyper(w, 4, 6, 3)
g <- 6*w - 5
m <- sum(g*p)
print(round(c(p, m, sum(g^2*p), sum((g-m)^2*p), sum(p[g>0])), 4))
# END
draws <- combn(c(rep(8,4),rep(2,6)),3)
net <- colSums(draws)-11
same(sort(unique(net)),g)
same(table(net),p*choose(10,3))
same(choose(10,3),120)
same(c(8-2,2*3-11),c(6,-5))
same(mom(g,p),c(mean(net),mean(net^2),var(net)*119/120))
same(m,6*3*4/10-5)
same(mom(g,p)[3],36*3*.4*.6*7/9)
same(sum(p[g>0]),mean(net>0))
print(c(g,p*120,mom(w,p)))
# Hypergeometric mean and variance (formula table and quick check)
hyp <- function(n,N,m) c(n*m/N, n*m/N*(1-m/N)*(N-n)/(N-1))
same(mom(w,p)[c(1,3)],hyp(3,10,4))
same(hyp(3,10,4),c(1.2,.56))
same(c(6*1.2-5,36*.56),c(2.2,20.16))
same(mom(0:6,dhyper(0:6,7,9,6))[c(1,3)],hyp(6,16,7))
# expectation-variance.md, example 2
# BEGIN
f <- function(x) pmax(3-abs(x), 0)/9
moment <- function(j) integrate(function(x) x^j*f(x), -3, 3)$value
print(c(moment(0), moment(1), moment(2)))
# END
same(uniroot(function(h) 2*area(function(x) (h-x)/9,0,h)-1,
             c(1,6),tol=1e-12)$root,3)
same(c(moment(0),moment(1),moment(2)),c(3^2/9,0,2/9*(3*3^3/3-3^4/4)))
M <- function(t) area(function(x) exp(t*x)*f(x),-3,3)
same(M(.2),2*(cosh(3*.2)-1)/(9*.2^2))
same((M(.001)+M(-.001)-2*M(0))/.001^2,moment(2),1e-6)
# expectation-variance.md, example 3
# BEGIN
k <- 0:60
px <- dpois(k, 1.6)
py <- dpois(k, 2.4)
p <- outer(px, py)
s <- outer(k, k, "+")
v <- outer(k, k, "*")
print(round(c(sum(s*p), sum((s-4)^2*p), sum(v*p),
              sum(v^2*p)-sum(v*p)^2), 4))
# END
# Guard truncation: bound the uncomputed second moments by shifted tails.
for(l in c(1.6,2.4)) {
  stopifnot((l^2+l)*ppois(58,l,lower.tail=FALSE)<1e-50)
  same(mom(k,dpois(k,l)),c(l,l+l^2,l))
  same(sum(exp(.2*k)*dpois(k,l)),exp(l*(exp(.2)-1)))
}
same(c(mom(s,p),mom(v,p)),c(4,20,4,1.6*2.4,(1.6+1.6^2)*(2.4+2.4^2),1.6*2.4*(1+1.6+2.4)))
print(c(mom(k,px),mom(k,py),mom(v,p)))
# expectation-variance.md, example 4
# BEGIN
x <- c(-1, -1, 1, 1)
y <- c(-1, 1, -1, 1)
p <- c(.3, .2, .2, .3)
u <- x+y
v <- x-y
print(c(sum(x*p), sum(y*p), sum(x*y*p), sum(u*v*p),
        sum(p[u==2]), sum(p[v==2]), sum(p[u==2 & v==2])))
# END
ix <- rep(1:4,c(3,2,2,3))
same(c(mom(x,p),mom(y,p)),rep(c(0,1,1),2))
same(c(cor(x[ix],y[ix]),cor(u[ix],v[ix])),c(.2,0))
same(sum(x*y*p),cov(x[ix],y[ix])*9/10)
same(prod(c(sum(p[u==2]),sum(p[v==2]))),.06)
same(mom(2*x-3*y+7,p)[3],4+9-12*.2)
print(mom(2*x-3*y+7,p))
# expectation-variance.md, example 5
# BEGIN
mu <- 144*.25
dx <- mu*.75
e <- 2*sqrt(dx)
print(round(c(mu, dx, 1-dx/e^2, 2*pnorm(e/sqrt(dx))-1), 4))
# END
same(mom(0:144,dbinom(0:144,144,.25))[c(1,3)],c(mu,dx))
same(c(mu,dx,e/sqrt(dx),1-dx/e^2),c(36,27,2,.75))
same(2*pnorm(2)-1,area(phi,-2,2))
stopifnot(sum(dbinom(0:144,144,.25)[abs(0:144-mu)<e])>=.75)
# expectation-variance.md, Check yourself
same(mom(0:15,dbinom(0:15,15,.2))[c(1,3)],c(15*.2,15*.2*.8))
same(sum((1:500)*dgeom(0:499,.2)),1/.2)
same(1/.2,5)
same(c(15*.2,15*.2*.8),c(3,2.4))
same(sum((s^2-2*outer(k,k,"*"))*outer(px,py)),4+16-2*1.6*2.4)
same(4+16-2*1.6*2.4,12.32)
same(1-8/4^2,.5)
same(8/(3*8)^2,1/72)
same(ppois(0,.2,lower.tail=FALSE),1-exp(-.2))
print(1-exp(-.2))

# continuous-rv.md, example 1
# BEGIN
d <- function(x) ifelse(x>2 & x<6, 3*(x-2)^2/64, 0)
F1 <- function(x) integrate(d, 2, min(6, max(2, x)))$value
print(round(c(F1(3), F1(5)-F1(3), 1-F1(4), F1(9), d(4),
              integrate(function(x) x*d(x), 2, 6)$value), 5))
# END
same(area(function(x) 3*(x-2)^2,2,6),(6-2)^3)
same(area(d,2,6),1)
for(b in 3:6) same(F1(b),pbeta((b-2)/4,3,1))
same(c(F1(3),F1(5)-F1(3),1-F1(4),F1(9),d(4)),c(1/64,26/64,7/8,1,12/64))
same(area(function(x) x*d(x),2,6),2+4*3/4)
same(c(d(9),F1(2),F1(6)),c(0,0,1))
same(F1(5),27/64)
# continuous-rv.md, example 2
# BEGIN
b <- -2 + 3/.3
p <- punif(1, -2, b)
print(round(c(b, p, 1-p, dgeom(3, p), dnbinom(3, 2, p)), 4))
# END
same(b,uniroot(function(b) punif(1,-2,b)-.3,c(2,15),tol=1e-12)$root)
same(c(p,1-p),c(3/10,7/10))
same(c(dgeom(3,p),dnbinom(3,2,p)),c(.7^3*.3,4*.3^2*.7^3))
same(area(function(x) x*dunif(x,-2,b),-2,b),(b-2)/2)
same(area(function(x) (x-3)^2/10,-2,b),(b+2)^2/12)
same(dunif(0,-2,b),1/10)
# continuous-rv.md, example 3
# BEGIN
x <- c(4, 17, 9, 20, 6, 19)
rate <- 1/mean(x)
print(round(c(mean(x), rate, pexp(5, rate, lower.tail = FALSE),
              qexp(.5, rate), exp(-5*(rate+.04)),
              pgamma(30, shape = 3, rate = rate, lower.tail = FALSE)), 4))
# END
same(c(sum(x),length(x),rate,mean(x)),c(75,6,.08,12.5))
same(rate,optimize(function(r) -sum(dexp(x,r,log=TRUE)),c(.01,.5),tol=1e-11)$minimum,1e-7)
same(pexp(5,rate,lower.tail=FALSE),exp(-rate*5))
same(exp(-rate*5),exp(-rate*12)/exp(-rate*7))
same(qexp(.5,rate),log(2)/rate)
same(exp(-5*(rate+.04)),pexp(5,.12,lower.tail=FALSE))
same(rate*60,4.8)
same(pgamma(30,3,rate,lower.tail=FALSE),ppois(2,30*rate))
same(c(3/rate,3/rate^2),c(37.5,468.75))
same(area(function(x) x*dgamma(x,3,rate),0,Inf),37.5)
same(area(function(x) (x-37.5)^2*dgamma(x,3,rate),0,Inf),468.75)
# continuous-rv.md, example 4
# BEGIN
print(round(c(dnorm(34, 34, 4), pnorm(39, 34, 4),
              pnorm(29, 34, 4, lower.tail = FALSE),
              pnorm(42, 34, 4)-pnorm(26, 34, 4)), 4))
# END
same(dnorm(34,34,4),1/(4*sqrt(2*pi)))
same(c((39-34)/4,(29-34)/4,(42-34)/4,(26-34)/4),c(1.25,-1.25,2,-2))
same(c(pnorm(39,34,4),1-pnorm(29,34,4)),rep(area(phi,-Inf,1.25),2))
same(pnorm(42,34,4)-pnorm(26,34,4),area(phi,-2,2))
same(4^2,16)
# continuous-rv.md, example 5
# BEGIN
F2 <- function(x) pnorm(x, -1, 2)
print(round(c(F2(0), F2(0)+1-F2(4), F2(0)-F2(-4)), 4))
# END
same(c(1/.25,-1/.25),c(4,-4))
same(c(F2(0),F2(4),F2(-4)),sapply(c(.5,2.5,-1.5),function(z) area(phi,-Inf,z)))
dy <- function(y) dnorm(1/y,-1,2)/y^2
same(F2(0)+1-F2(4),area(dy,-Inf,0)+area(dy,0,.25))
same(F2(0)-F2(-4),area(dy,-Inf,-.25))
# continuous-rv.md, Check yourself
same(c(mean(x),var(x),median(x),diff(range(x))),
     c(sum(x)/6,(sum(x*x)-75^2/6)/5,(9+17)/2,20-4))
print(c(mean(x),var(x),median(x),diff(range(x))))
same(area(function(x) 4*x^4,0,1),4/5)
same(area(function(x) 1-x^4,0,1),.8)
same(1/sqrt(1-.75),uniroot(function(b) 1-pbeta(1/b,2,1)-.75,c(1,4),tol=1e-12)$root)

# discrete-rv.md, example 1
# BEGIN
p <- c(.4, .6, .75)
b <- as.matrix(expand.grid(0:1, 0:1, 0:1))
prob <- apply(b, 1, function(v) prod(ifelse(v==1, p, 1-p)))
mass <- as.numeric(tapply(prob, rowSums(b), sum))
print(round(mass, 3))
print(round(cumsum(mass), 3))
# END
same(mass,c(.6*.4*.25,.4*.4*.25+.6*.6*.25+.6*.4*.75,
            .4*.6*.25+.4*.4*.75+.6*.6*.75,.4*.6*.75))
same(sum(mass),1)
same(cumsum(mass),c(.06,.37,.82,1))
same(sum(mass[3:4]),.63)
same(sort(prob[rowSums(b)==1]),c(.04,.09,.18))
same(sort(prob[rowSums(b)==2]),c(.06,.12,.27))
same(sum(mass[3:4]),sum(prob[rowSums(b)>1]))
print(c(prob,sum(mass[3:4])))
# discrete-rv.md, rare failures
same(round(ppois(5,3),4),.9161)
stopifnot(abs(ppois(5,3)-pbinom(5,3000,.001))<1e-3)
same(mom(40*(0:80),dpois(0:80,3))[c(1,3)],c(120,4800))
# discrete-rv.md, example 2
# BEGIN
p <- diff(c(0, .2, .8, 1))
a <- (3.4+p[1])/(p[2]+3*p[3])
x <- c(-1, a, 3*a)
print(c(p, a, sum(x*p), sum(p[x>=-1 & x<9])))
# END
same(p,c(.2,.6,.2))
same(mom(x,p)[1],3.4)
same(x,c(-1,3,9))
same(sum(p[x>=-1 & x<9]),.8)
same(.6+3*.2,1.2)
# discrete-rv.md, example 3
# BEGIN
p <- .3
print(round(c(dgeom(2,p), (1-p)^5, dnbinom(3,2,p),
              pbinom(1,5,p), dbinom(2,5,p)), 5))
# END
same(c(dgeom(2,p),dnbinom(3,2,p),pbinom(1,5,p),dbinom(2,5,p)),
     c(.7^2*.3,4*.3^2*.7^3,.7^5+5*.3*.7^4,10*.3^2*.7^3))
same(choose(8,3),56)
same(choose(4,1),4)
same(.7^5,pgeom(4,.3,lower.tail=FALSE))
same(pbinom(1,5,p),pnbinom(3,2,p,lower.tail=FALSE))
same(.7^5+sum(dgeom(0:4,p)),1)
# Draw without replacement: first marked position.
first <- apply(combn(8,3),2,min)
same(table(first)/length(first),choose(8-(1:6),2)/choose(8,3))
same(mean(first==6),prod((5:1)/(8:4)))
print(c(mean(first==6),mean(first==3)))
# discrete-rv.md, example 4
# BEGIN
k <- 2:5
p <- dhyper(k, 5, 4, 6)
hit <- dbinom(2, k, .5)
print(round(c(p, sum(p*hit), p[3]*hit[3]/sum(p*hit)), 4))
# END
same(p,choose(5,k)*choose(4,6-k)/choose(9,6))
same(k,max(0,6-4):min(6,5))
same(hit,choose(k,2)/2^k)
draw <- colSums(combn(c(rep(1,5),rep(0,4)),6))
same(table(draw),p*84)
same(mean(dbinom(2,draw,.5)),sum(p*hit))
same(sum((draw==4)*dbinom(2,draw,.5))/sum(dbinom(2,draw,.5)),p[3]*hit[3]/sum(p*hit))
same(choose(9,6),84)
print(c(p*84,hit,p[3]*hit[3]))
# discrete-rv.md, example 5
# BEGIN
x <- c(1, 4, 2, 3, 0, 2, 5, 3)
print(summary(x))
hist(x, breaks = seq(-.5, max(x)+.5, 1))
lam <- mean(x)
print(round(c(lam, dpois(3,lam), 1-ppois(1,lam),
              dpois(0,lam/2), ppois(14,7*lam), .4*lam), 4))
# END
same(c(sum(x),length(x),lam,lam/2,7*lam,.4*lam),c(20,8,2.5,1.25,17.5,1))
same(summary(x),c(0,1.75,2.5,2.5,3.25,5))
pm <- function(i,l) exp(-l)*l^i/factorial(i)
same(c(dpois(3,lam),1-ppois(1,lam),dpois(0,lam/2),ppois(14,7*lam)),
     c(pm(3,2.5),1-3.5*exp(-2.5),exp(-1.25),sum(pm(0:14,17.5))))
i <- 0:70
same(sum(dbinom(2,i,.4)*dpois(i,lam)),dpois(2,1))
same(sum(i*.4*dpois(i,lam)),.4*lam)
# discrete-rv.md, Check yourself
same(sum(1:5),15)
same(1/sum(1:5),2/(5*6))
same(sum((1:5)[4:5])/15,.6)
p <- 1-pbinom(1,4,.25)
same(p,1-.75^4-4*.25*.75^3)
same(1-pbinom(0,3,p),1-(1-p)^3)
print(c(p,1-(1-p)^3))
z <- c(0,2,5)
p <- c(.5,.3,.2)
same(sum(outer(p,p)[outer(z,z,"+")<=4]),.8^2)
same(sum(outer(p,p)[outer(z,z,"+")<=4]),.64)
# Secondary identities used in the formula tables and mixed tasks.
# expectation-variance.md: discrete uniform order and independent dice
for (sides in 2:12) {
  same(mom(0:(sides-1),rep(1/sides,sides))[c(1,3)],c((sides-1)/2,(sides^2-1)/12))
  j <- 2:(2*sides)
  masses <- (sides-abs(j-sides-1))/sides^2
  same(masses,table(outer(1:sides,1:sides,"+"))/sides^2)
  same(mom(j,masses)[c(1,3)],c(sides+1,(sides^2-1)/6))
}
# continuous-rv.md: triangular convolution and exponential rate conversion
for (s0 in c(.2,.8,1,1.3,1.7)) {
  overlap <- max(0,min(1,s0)-max(0,s0-1))
  same(overlap,if (s0<=1) s0 else 2-s0)
}
same(.08+.04,.12)
same(1-exp(-.12*5),pexp(5,.12))
same(1-F1(4),.875)
same(2*sqrt(16),42-34)
same(2*sqrt(16),34-26)
# discrete-rv.md: check the allocation formula by enumerating compositions
for (n in 3:7) {
  a <- expand.grid(0:n,0:n,0:n)
  a <- a[rowSums(a)==n,]
  same(nrow(a),choose(n+2,2))
  same(table(rowSums(a>0)),choose(3,1:3)*choose(n-1,0:2))
}
cat("All checks passed.\n")
